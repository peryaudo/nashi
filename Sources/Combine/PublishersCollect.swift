// SPDX-License-Identifier: Apache-2.0

extension Publishers {
    /// A publisher that publishes every element of its upstream as one array when the upstream finishes.
    public struct Collect<Upstream>: Publisher where Upstream: Publisher {
        public typealias Output = [Upstream.Output]

        public typealias Failure = Upstream.Failure

        public let upstream: Upstream

        public init(upstream: Upstream) {
            self.upstream = upstream
        }

        public func receive<S>(subscriber: S) where S: Subscriber, Upstream.Failure == S.Failure, S.Input == [Upstream.Output] {
            upstream.subscribe(ReducingSubscription<Upstream.Output, Upstream.Failure, S>(name: "Collect", downstream: subscriber, initial: [], failure: { $0 }, children: { [("count", $0?.count ?? 0)] }) { result, input in
                result?.append(input)
                return .proceed
            })
        }
    }

    /// A publisher that publishes the elements of its upstream in arrays of at most `count`.
    public struct CollectByCount<Upstream>: Publisher where Upstream: Publisher {
        public typealias Output = [Upstream.Output]

        public typealias Failure = Upstream.Failure

        public let upstream: Upstream

        public let count: Int

        public init(upstream: Upstream, count: Int) {
            self.upstream = upstream
            self.count = count
        }

        public func receive<S>(subscriber: S) where S: Subscriber, Upstream.Failure == S.Failure, S.Input == [Upstream.Output] {
            upstream.subscribe(CollectByCountSubscription<Upstream.Output, Upstream.Failure, S>(downstream: subscriber, count: count))
        }
    }
}

extension Publishers.Collect: Equatable where Upstream: Equatable {
    public static func == (lhs: Publishers.Collect<Upstream>, rhs: Publishers.Collect<Upstream>) -> Bool {
        lhs.upstream == rhs.upstream
    }
}

extension Publishers.CollectByCount: Equatable where Upstream: Equatable {
    public static func == (lhs: Publishers.CollectByCount<Upstream>, rhs: Publishers.CollectByCount<Upstream>) -> Bool {
        lhs.upstream == rhs.upstream && lhs.count == rhs.count
    }
}

extension Publisher {
    /// Publishes every element as one array once the upstream finishes.
    public func collect() -> Publishers.Collect<Self> {
        Publishers.Collect(upstream: self)
    }

    /// Publishes the elements in arrays of at most `count`.
    public func collect(_ count: Int) -> Publishers.CollectByCount<Self> {
        Publishers.CollectByCount(upstream: self, count: count)
    }
}

/// What `collect(_:)` subscribes to its upstream; it is also the subscription its downstream
/// receives.
///
/// A request for a number of arrays asks the upstream for that number times `count`, and the
/// demand the downstream hands back for a full array is passed back multiplied the same way. A
/// full array goes out as soon as its last element arrives. When the upstream finishes, an array
/// that is not full goes out before the end; a failure drops it. Elements that come once the
/// subscription has ended are dropped, while every completion is passed on. `lock` guards `status`
/// and `buffer`.
final class CollectByCountSubscription<Input, Failure, Downstream>: Subscriber, Subscription, CustomStringConvertible, CustomReflectable, CustomPlaygroundDisplayConvertible
where Failure: Error, Downstream: Subscriber, Downstream.Input == [Input], Downstream.Failure == Failure {
    private let downstream: Downstream
    private let count: Int
    private let lock = CombineLock()
    private var status = SubscriptionStatus.awaitingSubscription
    private var buffer: [Input] = []

    init(downstream: Downstream, count: Int) {
        self.downstream = downstream
        self.count = count
    }

    func receive(subscription: any Subscription) {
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
        let full = lock.withLock { () -> (accepted: Bool, batch: [Input]?) in
            guard case .subscribed = status else { return (false, nil) }
            buffer.append(input)
            guard buffer.count >= count else { return (true, nil) }
            let batch = buffer
            buffer = []
            return (true, batch)
        }
        guard let batch = full.batch else { return .none }
        return downstream.receive(batch) * count
    }

    func receive(completion: Subscribers.Completion<Failure>) {
        let rest = lock.withLock { () -> [Input] in
            let rest = buffer
            buffer = []
            status = .terminal
            return rest
        }
        if case .finished = completion, !rest.isEmpty {
            _ = downstream.receive(rest)
        }
        downstream.receive(completion: completion)
    }

    func request(_ demand: Subscribers.Demand) {
        let current = lock.withLock { status }
        if case .subscribed(let upstream) = current {
            upstream.request(demand * count)
        }
    }

    func cancel() {
        let ended = lock.withLock { () -> SubscriptionStatus in
            let ended = status
            status = .terminal
            buffer = []
            return ended
        }
        if case .subscribed(let upstream) = ended {
            upstream.cancel()
        }
    }

    var description: String {
        "CollectByCount"
    }

    var customMirror: Mirror {
        let (state, collected) = lock.withLock { (status, buffer) }
        var upstreamSubscription: (any Subscription)?
        if case .subscribed(let upstream) = state {
            upstreamSubscription = upstream
        }
        return Mirror(self, children: [("downstream", downstream), ("upstreamSubscription", upstreamSubscription as Any), ("buffer", collected), ("count", count)].map { (label: $0.0, value: $0.1) })
    }

    var playgroundDescription: Any {
        description
    }
}
