// SPDX-License-Identifier: Apache-2.0

extension Publishers {
    /// A publisher that writes a log message for each event of a subscription.
    public struct Print<Upstream>: Publisher where Upstream: Publisher {
        public typealias Output = Upstream.Output
        public typealias Failure = Upstream.Failure

        public let upstream: Upstream

        public let prefix: String

        public let stream: (any TextOutputStream)?

        public init(upstream: Upstream, prefix: String, to stream: (any TextOutputStream)? = nil) {
            self.upstream = upstream
            self.prefix = prefix
            self.stream = stream
        }

        public func receive<S>(subscriber: S)
        where S: Subscriber, Upstream.Failure == S.Failure, Upstream.Output == S.Input {
            upstream.subscribe(Inner(prefix: prefix, stream: stream, downstream: subscriber))
        }
    }
}

extension Publisher {
    /// Writes a log message for each event of a subscription.
    public func print(_ prefix: String = "", to stream: (any TextOutputStream)? = nil) -> Publishers.Print<Self> {
        Publishers.Print(upstream: self, prefix: prefix, to: stream)
    }
}

extension Publishers.Print {
    /// What `Print` subscribes to its upstream; it is also the subscription its downstream receives.
    ///
    /// It writes one line for every event it sees, also after a cancel or a completion, and passes
    /// the event on; a cancel or a completion releases the upstream's subscription, so later requests
    /// and cancels are written but go nowhere. Each line is written with `Swift.print(_:to:)` to a
    /// copy of the stream, or to the standard output when there is no stream.
    private final class Inner<Downstream>: Subscriber, Subscription, CustomStringConvertible, CustomReflectable, CustomPlaygroundDisplayConvertible
    where Downstream: Subscriber {
        typealias Input = Downstream.Input
        typealias Failure = Downstream.Failure

        private enum Status {
            case awaitingSubscription
            case subscribed(any Subscription)
            case terminal
        }

        private let prefix: String
        private let stream: (any TextOutputStream)?
        private let downstream: Downstream
        private let lock = CombineLock()
        private var status = Status.awaitingSubscription

        init(prefix: String, stream: (any TextOutputStream)?, downstream: Downstream) {
            self.prefix = prefix
            self.stream = stream
            self.downstream = downstream
        }

        private func log(_ message: String) {
            let line = prefix.isEmpty ? message : "\(prefix): \(message)"
            if let stream {
                write(line, to: stream)
            } else {
                Swift.print(line)
            }
        }

        private func write<Target: TextOutputStream>(_ line: String, to stream: Target) {
            var copy = stream
            Swift.print(line, to: &copy)
        }

        private static func text(_ demand: Subscribers.Demand) -> String {
            if let max = demand.max {
                return "max: (\(max))"
            }
            return "unlimited"
        }

        func receive(subscription: any Subscription) {
            log("receive subscription: (\(subscription))")
            let accepted = lock.withLock { () -> Bool in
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
            log("receive value: (\(input))")
            let demand = downstream.receive(input)
            if demand > .none {
                log("request \(Self.text(demand)) (synchronous)")
            }
            return demand
        }

        func receive(completion: Subscribers.Completion<Failure>) {
            switch completion {
            case .finished:
                log("receive finished")
            case .failure(let error):
                log("receive error: (\(error))")
            }
            lock.withLock { status = .terminal }
            downstream.receive(completion: completion)
        }

        func request(_ demand: Subscribers.Demand) {
            log("request \(Self.text(demand))")
            let subscription = lock.withLock { () -> (any Subscription)? in
                guard case .subscribed(let subscription) = status else { return nil }
                return subscription
            }
            subscription?.request(demand)
        }

        func cancel() {
            log("receive cancel")
            let subscription = lock.withLock { () -> (any Subscription)? in
                guard case .subscribed(let subscription) = status else { return nil }
                status = .terminal
                return subscription
            }
            subscription?.cancel()
        }

        var description: String {
            "Print"
        }

        var customMirror: Mirror {
            Mirror(self, children: [:])
        }

        var playgroundDescription: Any {
            description
        }
    }
}
