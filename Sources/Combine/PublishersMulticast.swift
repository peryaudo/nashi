// SPDX-License-Identifier: Apache-2.0

extension Publishers {
    /// A connectable publisher that hands its upstream's events to its subscribers through one
    /// subject, which the closure makes the first time a subscriber attaches or `connect()` runs.
    public final class Multicast<Upstream, SubjectType>: ConnectablePublisher where Upstream: Publisher, SubjectType: Subject, Upstream.Failure == SubjectType.Failure, Upstream.Output == SubjectType.Output {
        public typealias Output = Upstream.Output

        public typealias Failure = Upstream.Failure

        public final let upstream: Upstream

        public final let createSubject: () -> SubjectType

        private let lock = CombineLock()
        private var subject: SubjectType?

        public init(upstream: Upstream, createSubject: @escaping () -> SubjectType) {
            self.upstream = upstream
            self.createSubject = createSubject
        }

        public final func receive<S>(subscriber: S) where S: Subscriber, Upstream.Failure == S.Failure, Upstream.Output == S.Input {
            sharedSubject().subscribe(Inner(downstream: subscriber))
        }

        public final func connect() -> any Cancellable {
            upstream.subscribe(sharedSubject())
        }

        /// The one subject of this publisher; the closure runs outside the lock so that it may
        /// reach the publisher again.
        private func sharedSubject() -> SubjectType {
            if let subject = lock.withLock({ subject }) {
                return subject
            }
            let made = createSubject()
            return lock.withLock {
                if let subject {
                    return subject
                }
                subject = made
                return made
            }
        }

        /// What one subscriber is attached to the subject through. It keeps its subscriber for
        /// as long as it lives, as the simulator does after a cancel or a completion.
        private final class Inner<Downstream>: Subscriber, Subscription, CustomStringConvertible, CustomReflectable, CustomPlaygroundDisplayConvertible
        where Downstream: Subscriber, Downstream.Input == Upstream.Output, Downstream.Failure == Upstream.Failure {
            typealias Input = Upstream.Output
            typealias Failure = Upstream.Failure

            private let lock = CombineLock()
            private let downstream: Downstream
            private var status = SubscriptionStatus.awaitingSubscription

            init(downstream: Downstream) {
                self.downstream = downstream
            }

            func receive(subscription: any Subscription) {
                let accepted: Bool = lock.withLock {
                    guard case .awaitingSubscription = status else { return false }
                    status = .subscribed(subscription)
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
                let previous: SubscriptionStatus = lock.withLock {
                    let previous = status
                    status = .terminal
                    return previous
                }
                if case .subscribed(let upstream) = previous {
                    upstream.cancel()
                }
            }

            var description: String {
                "Multicast"
            }

            var customMirror: Mirror {
                Mirror(self, children: [])
            }

            var playgroundDescription: Any {
                description
            }
        }
    }
}

extension Publisher {
    /// Shares the upstream's events among subscribers through the subject the closure makes.
    public func multicast<S>(_ createSubject: @escaping () -> S) -> Publishers.Multicast<Self, S> where S: Subject, Failure == S.Failure, Output == S.Output {
        Publishers.Multicast(upstream: self, createSubject: createSubject)
    }

    /// Shares the upstream's events among subscribers through the subject given.
    public func multicast<S>(subject: S) -> Publishers.Multicast<Self, S> where S: Subject, Failure == S.Failure, Output == S.Output {
        Publishers.Multicast(upstream: self, createSubject: { subject })
    }
}
