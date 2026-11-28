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
            upstream.subscribe(ReduceProducer<Upstream.Output, Upstream.Failure, S>(name: "Collect", downstream: subscriber, initial: [], mirrorShape: .count({ $0?.count ?? 0 }), convertFailure: { $0 }) { result, input in
                result?.append(input)
                return .continue
            })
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
            upstream.subscribe(CollectByCountSubscriber<Upstream.Output, S>(downstream: subscriber, count: count))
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
/// Each request of the downstream reaches the upstream multiplied by `count`, and so does the demand
/// the downstream returns for an array. A full buffer is published at once; when the upstream
/// finishes, what is left in the buffer is published before the end. `cancel()` empties the buffer.
/// `lock` guards `status` and `buffer`.
final class CollectByCountSubscriber<Input, Downstream>: Subscriber, Subscription, CustomStringConvertible, CustomReflectable, CustomPlaygroundDisplayConvertible
where Downstream: Subscriber, Downstream.Input == [Input] {
    typealias Failure = Downstream.Failure

    private enum Status {
        case awaitingSubscription
        case subscribed(any Subscription)
        case terminal
    }

    private let downstream: Downstream
    private let count: Int
    private let lock = CombineLock()
    private var status = Status.awaitingSubscription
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
            status = .terminal
            defer { buffer = [] }
            return buffer
        }
        if case .finished = completion, !rest.isEmpty {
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
        let ended = lock.withLock { () -> Status in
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
        var upstream: (any Subscription)?
        if case .subscribed(let subscription) = status {
            upstream = subscription
        }
        return Mirror(self, children: ["downstream": downstream, "upstreamSubscription": upstream as Any, "buffer": buffer, "count": count])
    }

    var playgroundDescription: Any {
        description
    }
}
