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
            upstream.subscribe(RetrySubscription(upstream: upstream, retries: retries, downstream: subscriber))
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

/// What `retry` subscribes to every attempt of its upstream; it is also the one subscription its
/// subscriber receives. A failure with retries left subscribes to the upstream again, without
/// cancelling the attempt that failed, and the next attempt is asked for the demand still
/// outstanding; a negative count never runs out, as `nil` does not. The subscriber is released
/// once the stream has ended or been cancelled.
final class RetrySubscription<Upstream, Downstream>: Subscriber, Subscription, CustomStringConvertible, CustomReflectable, CustomPlaygroundDisplayConvertible
where Upstream: Publisher, Downstream: Subscriber, Upstream.Output == Downstream.Input, Upstream.Failure == Downstream.Failure {
    typealias Input = Upstream.Output
    typealias Failure = Upstream.Failure

    private enum Stage {
        case awaiting
        case subscribed(any Subscription)
        case ended
        case cancelled

        var isLive: Bool {
            switch self {
            case .awaiting, .subscribed: return true
            case .ended, .cancelled: return false
            }
        }
    }

    private enum Handover {
        case refuse
        case first(Downstream?)
        case later(Subscribers.Demand)
    }

    private enum Ending {
        case ignore
        case again
        case deliver(Downstream?)
    }

    private let upstream: Upstream
    private let lock = CombineLock()
    private var remaining: Int?
    private var downstream: Downstream?
    private var handedDown = false
    private var demand = Subscribers.Demand.none
    private var stage = Stage.awaiting

    init(upstream: Upstream, retries: Int?, downstream: Downstream) {
        self.upstream = upstream
        self.remaining = retries
        self.downstream = downstream
    }

    func receive(subscription: any Subscription) {
        let handover = lock.withLock { () -> Handover in
            guard case .awaiting = stage else { return .refuse }
            stage = .subscribed(subscription)
            if handedDown { return .later(demand) }
            handedDown = true
            return .first(downstream)
        }
        switch handover {
        case .refuse:
            subscription.cancel()
        case .first(let downstream):
            downstream?.receive(subscription: self)
        case .later(let outstanding):
            if outstanding > 0 {
                subscription.request(outstanding)
            }
        }
    }

    func receive(_ input: Input) -> Subscribers.Demand {
        let target = lock.withLock { () -> Downstream? in
            guard stage.isLive else { return nil }
            precondition(demand > 0, "Retry: the upstream sent an element the subscriber has not requested")
            if demand != .unlimited { demand -= 1 }
            return downstream
        }
        guard let target else { return .none }
        let more = target.receive(input)
        guard more > 0 else { return .none }
        let current = lock.withLock { () -> (any Subscription)? in
            guard stage.isLive else { return nil }
            demand += more
            if case .subscribed(let subscription) = stage { return subscription }
            return nil
        }
        current?.request(more)
        return .none
    }

    func receive(completion: Subscribers.Completion<Failure>) {
        let ending = lock.withLock { () -> Ending in
            guard stage.isLive else { return .ignore }
            if case .failure = completion, remaining != 0 {
                if let count = remaining, count > 0 { remaining = count - 1 }
                stage = .awaiting
                return .again
            }
            stage = .ended
            defer { downstream = nil }
            return .deliver(downstream)
        }
        switch ending {
        case .ignore:
            break
        case .again:
            upstream.subscribe(self)
        case .deliver(let downstream):
            downstream?.receive(completion: completion)
        }
    }

    func request(_ demand: Subscribers.Demand) {
        let current = lock.withLock { () -> (any Subscription)? in
            guard stage.isLive else { return nil }
            self.demand += demand
            if case .subscribed(let subscription) = stage { return subscription }
            return nil
        }
        current?.request(demand)
    }

    func cancel() {
        let current = lock.withLock { () -> (any Subscription)? in
            let ended = stage
            guard ended.isLive else { return nil }
            stage = .cancelled
            downstream = nil
            if case .subscribed(let subscription) = ended { return subscription }
            return nil
        }
        current?.cancel()
    }

    var description: String {
        "Retry"
    }

    var customMirror: Mirror {
        Mirror(self, children: [])
    }

    var playgroundDescription: Any {
        description
    }
}
