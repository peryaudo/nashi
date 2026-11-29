// SPDX-License-Identifier: Apache-2.0

extension Publishers {
    /// A publisher that calls `connect()` on its upstream when a subscriber attaches while none
    /// is attached, and cancels that connection when the last attached subscriber cancels.
    ///
    /// A completion does not count as leaving: after it the connection stays held, and a
    /// subscriber that attaches then makes no new one.
    public class Autoconnect<Upstream>: Publisher where Upstream: ConnectablePublisher {
        public typealias Output = Upstream.Output

        public typealias Failure = Upstream.Failure

        public final let upstream: Upstream

        private let lock = CombineLock()
        private var attached = 0
        private var connection: (any Cancellable)?
        private var connecting = false

        public init(upstream: Upstream) {
            self.upstream = upstream
        }

        public func receive<S>(subscriber: S) where S: Subscriber, Upstream.Failure == S.Failure, Upstream.Output == S.Input {
            let first: Bool = lock.withLock {
                precondition(!connecting, "Publishers.Autoconnect: a subscriber attached while its connect() to the upstream was in progress")
                attached += 1
                return attached == 1
            }
            upstream.subscribe(Inner(parent: self, downstream: subscriber))
            guard first else { return }
            lock.withLock { connecting = true }
            let made = upstream.connect()
            lock.withLock {
                connecting = false
                connection = made
            }
        }

        fileprivate func detach() {
            let ended: (any Cancellable)? = lock.withLock {
                attached -= 1
                guard attached == 0 else { return nil }
                let ended = connection
                connection = nil
                return ended
            }
            ended?.cancel()
        }

        /// What one subscriber is attached to the upstream through; its description is that of
        /// the upstream's subscription.
        private final class Inner<Downstream>: Subscriber, Subscription, CustomStringConvertible, CustomPlaygroundDisplayConvertible
        where Downstream: Subscriber, Downstream.Input == Upstream.Output, Downstream.Failure == Upstream.Failure {
            typealias Input = Upstream.Output
            typealias Failure = Upstream.Failure

            private let lock = CombineLock()
            private let parent: Autoconnect
            private let downstream: Downstream
            private var status = SubscriptionStatus.awaitingSubscription
            private var given: (any Subscription)?
            private var cancelled = false

            init(parent: Autoconnect, downstream: Downstream) {
                self.parent = parent
                self.downstream = downstream
            }

            func receive(subscription: any Subscription) {
                let accepted: Bool = lock.withLock {
                    guard case .awaitingSubscription = status else { return false }
                    status = .subscribed(subscription)
                    given = subscription
                    return true
                }
                guard accepted else {
                    subscription.cancel()
                    return
                }
                downstream.receive(subscription: self)
            }

            func receive(_ input: Input) -> Subscribers.Demand {
                let subscribed: Bool = lock.withLock {
                    if case .subscribed = status { return true }
                    return false
                }
                guard subscribed else { return .none }
                return downstream.receive(input)
            }

            func receive(completion: Subscribers.Completion<Failure>) {
                let subscribed: Bool = lock.withLock {
                    guard case .subscribed = status else { return false }
                    status = .terminal
                    return true
                }
                guard subscribed else { return }
                downstream.receive(completion: completion)
            }

            func request(_ demand: Subscribers.Demand) {
                let upstream: (any Subscription)? = lock.withLock {
                    if case .subscribed(let upstream) = status { return upstream }
                    return nil
                }
                upstream?.request(demand)
            }

            func cancel() {
                let previous: SubscriptionStatus? = lock.withLock {
                    guard !cancelled else { return nil }
                    cancelled = true
                    let previous = status
                    status = .terminal
                    return previous
                }
                guard let previous else { return }
                if case .subscribed(let upstream) = previous {
                    upstream.cancel()
                }
                parent.detach()
            }

            var description: String {
                guard let given = lock.withLock({ given }) else { return "Autoconnect" }
                return String(describing: given)
            }

            var playgroundDescription: Any {
                guard let given = lock.withLock({ given }) else { return description }
                if let shown = given as? CustomPlaygroundDisplayConvertible {
                    return shown.playgroundDescription
                }
                return description
            }
        }
    }
}

extension ConnectablePublisher {
    /// Connects to the upstream when the first subscriber attaches.
    public func autoconnect() -> Publishers.Autoconnect<Self> {
        Publishers.Autoconnect(upstream: self)
    }
}
