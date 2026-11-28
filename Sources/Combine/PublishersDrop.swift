// SPDX-License-Identifier: Apache-2.0

extension Publishers {
    /// A publisher that omits a number of elements and republishes the ones after them.
    public struct Drop<Upstream>: Publisher where Upstream: Publisher {
        public typealias Output = Upstream.Output

        public typealias Failure = Upstream.Failure

        public let upstream: Upstream

        public let count: Int

        public init(upstream: Upstream, count: Int) {
            self.upstream = upstream
            self.count = count
        }

        public func receive<S>(subscriber: S) where S: Subscriber, Upstream.Failure == S.Failure, Upstream.Output == S.Input {
            precondition(count >= 0, "Publishers.Drop was subscribed to with a negative count")
            let inner = DropSubscription<S>(downstream: subscriber, count: count)
            subscriber.receive(subscription: inner)
            upstream.subscribe(inner)
        }
    }
}

extension Publishers.Drop: Equatable where Upstream: Equatable {
    public static func == (lhs: Publishers.Drop<Upstream>, rhs: Publishers.Drop<Upstream>) -> Bool {
        lhs.upstream == rhs.upstream && lhs.count == rhs.count
    }
}

extension Publisher {
    /// Omits the given number of elements and republishes the ones after them.
    public func dropFirst(_ count: Int = 1) -> Publishers.Drop<Self> {
        Publishers.Drop(upstream: self, count: count)
    }
}

/// What `dropFirst(_:)` subscribes to its upstream; it is also the subscription its downstream
/// receives, which it hands over before it subscribes to the upstream.
///
/// The requests of the downstream wait until the upstream hands over a subscription, which is then
/// asked for them and for the elements still to be dropped; later requests are passed on as they
/// come. The first `count` elements, whenever they arrive, are dropped with no demand handed back;
/// every element after them and every completion are passed on as they arrive, also after a
/// completion or a `cancel()`. A completion or a `cancel()` lets go of the upstream's subscription,
/// so no request reaches it afterwards. `lock` guards every stored variable.
final class DropSubscription<Downstream>: Subscriber, Subscription, CustomStringConvertible, CustomReflectable, CustomPlaygroundDisplayConvertible
where Downstream: Subscriber {
    typealias Input = Downstream.Input
    typealias Failure = Downstream.Failure

    private let downstream: Downstream
    private let lock = CombineLock()
    private var upstream: (any Subscription)?
    private var pending = Subscribers.Demand.none
    private var remaining: Int
    private var cancelled = false

    init(downstream: Downstream, count: Int) {
        self.downstream = downstream
        self.remaining = count
    }

    func receive(subscription: any Subscription) {
        let demand = lock.withLock { () -> Subscribers.Demand? in
            guard upstream == nil, !cancelled else { return nil }
            upstream = subscription
            let demand = pending + remaining
            pending = .none
            return demand
        }
        guard let demand else {
            subscription.cancel()
            return
        }
        if demand > 0 {
            subscription.request(demand)
        }
    }

    func receive(_ input: Input) -> Subscribers.Demand {
        let drops = lock.withLock { () -> Bool in
            guard remaining > 0 else { return false }
            remaining -= 1
            return true
        }
        guard !drops else { return .none }
        return downstream.receive(input)
    }

    func receive(completion: Subscribers.Completion<Failure>) {
        lock.withLock { upstream = nil }
        downstream.receive(completion: completion)
    }

    func request(_ demand: Subscribers.Demand) {
        let current = lock.withLock { () -> (any Subscription)? in
            guard !cancelled else { return nil }
            guard let upstream else {
                pending += demand
                return nil
            }
            return upstream
        }
        current?.request(demand)
    }

    func cancel() {
        let current = lock.withLock { () -> (any Subscription)? in
            cancelled = true
            defer { upstream = nil }
            return upstream
        }
        current?.cancel()
    }

    var description: String {
        "Drop"
    }

    var customMirror: Mirror {
        Mirror(self, children: [:])
    }

    var playgroundDescription: Any {
        description
    }
}
