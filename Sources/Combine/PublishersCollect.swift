// SPDX-License-Identifier: Apache-2.0

extension Publishers {
    /// A publisher that gathers every element of its upstream into one array.
    public struct Collect<Upstream>: Publisher where Upstream: Publisher {
        public typealias Output = [Upstream.Output]

        public typealias Failure = Upstream.Failure

        public let upstream: Upstream

        public init(upstream: Upstream) {
            self.upstream = upstream
        }

        public func receive<S>(subscriber: S) where S: Subscriber, Upstream.Failure == S.Failure, S.Input == [Upstream.Output] {
            let fold = ReducingFold<Upstream.Output, [Upstream.Output], S.Failure>.inPlace { elements, input in
                if elements == nil {
                    elements = []
                }
                elements?.append(input)
            }
            upstream.subscribe(ReducingSubscription(name: "Collect", downstream: subscriber, initial: nil, fold: fold, result: { $0 ?? [] }, failure: { $0 }, summary: { [("count", $0?.count ?? 0)] }))
        }
    }

    /// A publisher that gathers the elements of its upstream into arrays of at most a given count.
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
    /// Gathers every element into one array, published when the upstream finishes.
    public func collect() -> Publishers.Collect<Self> {
        Publishers.Collect(upstream: self)
    }

    /// Gathers the elements into arrays of at most the given count.
    public func collect(_ count: Int) -> Publishers.CollectByCount<Self> {
        Publishers.CollectByCount(upstream: self, count: count)
    }
}

/// What `collect(_:)` subscribes to its upstream; it is also the subscription its downstream
/// receives.
///
/// It asks the upstream for `count` times each request of the downstream, and publishes the
/// elements as an array as soon as `count` of them have arrived, whatever the downstream
/// requested, handing the upstream back `count` times the demand the downstream returns. A normal
/// end publishes the elements left over first; every completion is passed on, also one that comes
/// before the subscription or after the end. `lock` guards `status` and `buffer`.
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
        let full = lock.withLock { () -> [Input]? in
            guard case .subscribed = status else { return nil }
            buffer.append(input)
            guard buffer.count == count else { return nil }
            defer { buffer = [] }
            return buffer
        }
        guard let full else { return .none }
        return downstream.receive(full) * count
    }

    func receive(completion: Subscribers.Completion<Failure>) {
        let rest = lock.withLock { () -> [Input] in
            defer {
                status = .terminal
                buffer = []
            }
            guard case .subscribed = status, case .finished = completion else { return [] }
            return buffer
        }
        if !rest.isEmpty {
            _ = downstream.receive(rest)
        }
        downstream.receive(completion: completion)
    }

    func request(_ demand: Subscribers.Demand) {
        let current = lock.withLock { status }
        guard case .subscribed(let upstream) = current else { return }
        upstream.request(demand * count)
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
        let (status, buffer) = lock.withLock { (self.status, self.buffer) }
        let upstreamSubscription: (any Subscription)?
        if case .subscribed(let upstream) = status {
            upstreamSubscription = upstream
        } else {
            upstreamSubscription = nil
        }
        let children: [(label: String?, value: Any)] = [
            ("downstream", downstream),
            ("upstreamSubscription", upstreamSubscription as Any),
            ("buffer", buffer),
            ("count", count),
        ]
        return Mirror(self, children: children)
    }

    var playgroundDescription: Any {
        description
    }
}
