// SPDX-License-Identifier: Apache-2.0

extension Publishers {
    /// A publisher that gathers the elements of its upstream into one array.
    public struct Collect<Upstream>: Publisher where Upstream: Publisher {
        public typealias Output = [Upstream.Output]

        public typealias Failure = Upstream.Failure

        public let upstream: Upstream

        public init(upstream: Upstream) {
            self.upstream = upstream
        }

        public func receive<S>(subscriber: S) where S: Subscriber, S.Input == [Upstream.Output], Upstream.Failure == S.Failure {
            upstream.subscribe(ReducingSubscription<Upstream.Output, [Upstream.Output], Upstream.Failure, S>(
                name: "Collect", downstream: subscriber, initial: [], mapFailure: { $0 },
                mirrorChildren: { ["count": $0?.count ?? 0] }
            ) { result, input in
                result!.append(input)
                return .proceed
            })
        }
    }

    /// A publisher that gathers the elements of its upstream into arrays of at most a given length.
    public struct CollectByCount<Upstream>: Publisher where Upstream: Publisher {
        public typealias Output = [Upstream.Output]

        public typealias Failure = Upstream.Failure

        public let upstream: Upstream

        public let count: Int

        public init(upstream: Upstream, count: Int) {
            self.upstream = upstream
            self.count = count
        }

        public func receive<S>(subscriber: S) where S: Subscriber, S.Input == [Upstream.Output], Upstream.Failure == S.Failure {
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

    /// Gathers the elements into arrays of at most the given length.
    public func collect(_ count: Int) -> Publishers.CollectByCount<Self> {
        Publishers.CollectByCount(upstream: self, count: count)
    }
}

/// What `collect(_:)` subscribes to its upstream; it is also the subscription its downstream
/// receives.
///
/// It asks the upstream for `count` elements for each one array the downstream requests, and hands
/// back for each full array `count` times what the downstream handed back; a count below one
/// publishes every element as an array of one and asks the upstream for nothing, and a request of
/// `.none` is not passed on. Every array is
/// published when it is full, whatever the downstream requested. A normal end publishes the
/// elements gathered so far first; a failure drops them. A completion is passed on in every state,
/// while elements count only while the upstream's subscription is held. `lock` guards `status`
/// and `buffer`.
final class CollectByCountSubscription<Input, Failure, Downstream>: Subscriber, Subscription, CustomStringConvertible, CustomReflectable, CustomPlaygroundDisplayConvertible
where Failure: Error, Downstream: Subscriber, Downstream.Input == [Input], Downstream.Failure == Failure {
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
            guard buffer.count >= count else { return nil }
            defer { buffer = [] }
            return buffer
        }
        guard let full else { return .none }
        let demand = downstream.receive(full)
        return count > 0 ? demand * count : .none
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
        guard demand > .none, count > 0 else { return }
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
        var upstreamSubscription: (any Subscription)?
        if case .subscribed(let upstream) = status {
            upstreamSubscription = upstream
        }
        return Mirror(self, children: ["downstream": downstream, "upstreamSubscription": upstreamSubscription as Any, "buffer": buffer, "count": count])
    }

    var playgroundDescription: Any {
        description
    }
}
