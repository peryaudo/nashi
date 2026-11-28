// SPDX-License-Identifier: Apache-2.0

extension Publishers {
    /// A publisher that subscribes to its upstream again when the upstream fails.
    public struct Retry<Upstream>: Publisher where Upstream: Publisher {
        public typealias Output = Upstream.Output

        public typealias Failure = Upstream.Failure

        public let upstream: Upstream

        public let retries: Int?

        public init(upstream: Upstream, retries: Int?) {
            self.upstream = upstream
            self.retries = retries
        }

        public func receive<S>(subscriber: S) where S: Subscriber, Upstream.Failure == S.Failure, Upstream.Output == S.Input {
            upstream.subscribe(RetrySubscription(downstream: subscriber, upstream: upstream, retries: retries))
        }
    }
}

extension Publishers.Retry: Equatable where Upstream: Equatable {
    public static func == (lhs: Publishers.Retry<Upstream>, rhs: Publishers.Retry<Upstream>) -> Bool {
        lhs.upstream == rhs.upstream && lhs.retries == rhs.retries
    }
}

extension Publisher {
    /// Subscribes to this publisher again when it fails, at most `retries` times.
    public func retry(_ retries: Int) -> Publishers.Retry<Self> {
        Publishers.Retry(upstream: self, retries: retries)
    }
}

/// What `retry(_:)` subscribes to every attempt of its upstream; it is also the one subscription
/// its downstream receives, at the first subscription any attempt hands over.
///
/// It counts the demand the downstream has outstanding, passes requests on to the current
/// attempt, and turns the demand the downstream hands back for an element into a request. A
/// failure from any attempt subscribes to the upstream again while retries are left (`nil` and
/// a negative count never run out) and the new attempt is asked for the outstanding demand; the
/// last failure, a normal end, or `cancel()` ends it and lets the downstream go. A subscription
/// handed over while one is held, or after the end, is cancelled. It stops the process, as the
/// simulator does, at an element before the first subscription and at an element beyond the
/// demand while an attempt's subscription is held. `lock` guards every stored variable.
final class RetrySubscription<Upstream, Downstream>: Subscriber, Subscription, CustomStringConvertible, CustomReflectable, CustomPlaygroundDisplayConvertible
where Upstream: Publisher, Downstream: Subscriber, Downstream.Input == Upstream.Output, Downstream.Failure == Upstream.Failure {
    typealias Input = Upstream.Output
    typealias Failure = Upstream.Failure

    private enum Status {
        case awaitingSubscription
        case subscribed(any Subscription)
        case terminal
    }

    /// What a completion of an attempt leads to.
    private enum Outcome {
        case ignore
        case subscribeAgain
        case end(Downstream)
    }

    private let upstream: Upstream
    private let lock = CombineLock()
    private var downstream: Downstream?
    private var remaining: Int?
    private var status = Status.awaitingSubscription
    private var handedOver = false
    private var demand = Subscribers.Demand.none

    init(downstream: Downstream, upstream: Upstream, retries: Int?) {
        self.downstream = downstream
        self.upstream = upstream
        self.remaining = retries
    }

    func receive(subscription: any Subscription) {
        let accepted = lock.withLock { () -> (downstream: Downstream?, demand: Subscribers.Demand)? in
            guard case .awaitingSubscription = status else { return nil }
            status = .subscribed(subscription)
            defer { handedOver = true }
            return (handedOver ? nil : downstream, demand)
        }
        guard let accepted else {
            subscription.cancel()
            return
        }
        accepted.downstream?.receive(subscription: self)
        if accepted.demand > 0 {
            subscription.request(accepted.demand)
        }
    }

    func receive(_ input: Input) -> Subscribers.Demand {
        let target = lock.withLock { () -> Downstream? in
            guard let downstream else { return nil }
            switch status {
            case .awaitingSubscription:
                precondition(handedOver, "Retry received an element before a subscription")
            case .subscribed:
                precondition(demand > 0, "Retry received an element without demand")
            case .terminal:
                break
            }
            if demand > 0 {
                demand -= 1
            }
            return downstream
        }
        guard let target else { return .none }
        let more = target.receive(input)
        guard more > 0 else { return .none }
        let current = lock.withLock { () -> (any Subscription)? in
            guard downstream != nil else { return nil }
            demand += more
            guard case .subscribed(let subscription) = status else { return nil }
            return subscription
        }
        current?.request(more)
        return .none
    }

    func receive(completion: Subscribers.Completion<Failure>) {
        let outcome = lock.withLock { () -> Outcome in
            guard let downstream else { return .ignore }
            if case .failure = completion, remaining != 0 {
                if let left = remaining, left > 0 {
                    remaining = left - 1
                }
                status = .awaitingSubscription
                return .subscribeAgain
            }
            status = .terminal
            self.downstream = nil
            return .end(downstream)
        }
        switch outcome {
        case .ignore:
            return
        case .subscribeAgain:
            upstream.subscribe(self)
        case .end(let downstream):
            downstream.receive(completion: completion)
        }
    }

    func request(_ demand: Subscribers.Demand) {
        let current = lock.withLock { () -> (any Subscription)? in
            guard downstream != nil else { return nil }
            self.demand += demand
            guard case .subscribed(let subscription) = status else { return nil }
            return subscription
        }
        current?.request(demand)
    }

    func cancel() {
        let current = lock.withLock { () -> (any Subscription)? in
            guard downstream != nil else { return nil }
            downstream = nil
            defer { status = .terminal }
            guard case .subscribed(let subscription) = status else { return nil }
            return subscription
        }
        current?.cancel()
    }

    var description: String {
        "Retry"
    }

    var customMirror: Mirror {
        Mirror(self, children: [:])
    }

    var playgroundDescription: Any {
        description
    }
}
