// SPDX-License-Identifier: Apache-2.0

extension Publishers {
    /// A publisher that combines the latest elements of two publishers into tuples.
    public struct CombineLatest<A, B>: Publisher where A: Publisher, B: Publisher, A.Failure == B.Failure {
        public typealias Output = (A.Output, B.Output)

        public typealias Failure = A.Failure

        public init(_ a: A, _ b: B) {
            self.a = a
            self.b = b
        }

        public let a: A

        public let b: B

        public func receive<S>(subscriber: S) where S: Subscriber, B.Failure == S.Failure, S.Input == (A.Output, B.Output) {
            let combination = CombineLatestSubscription<S>(downstream: subscriber, count: 2) { values in (values[0] as! A.Output, values[1] as! B.Output) }
            a.subscribe(CombineLatestSide<A.Output, S>(combination, 0))
            b.subscribe(CombineLatestSide<B.Output, S>(combination, 1))
            combination.start()
        }
    }

    /// A publisher that combines the latest elements of three publishers into tuples.
    public struct CombineLatest3<A, B, C>: Publisher where A: Publisher, B: Publisher, C: Publisher, A.Failure == B.Failure, B.Failure == C.Failure {
        public typealias Output = (A.Output, B.Output, C.Output)

        public typealias Failure = A.Failure

        public init(_ a: A, _ b: B, _ c: C) {
            self.a = a
            self.b = b
            self.c = c
        }

        public let a: A

        public let b: B

        public let c: C

        public func receive<S>(subscriber: S) where S: Subscriber, C.Failure == S.Failure, S.Input == (A.Output, B.Output, C.Output) {
            let combination = CombineLatestSubscription<S>(downstream: subscriber, count: 3) { values in (values[0] as! A.Output, values[1] as! B.Output, values[2] as! C.Output) }
            a.subscribe(CombineLatestSide<A.Output, S>(combination, 0))
            b.subscribe(CombineLatestSide<B.Output, S>(combination, 1))
            c.subscribe(CombineLatestSide<C.Output, S>(combination, 2))
            combination.start()
        }
    }

    /// A publisher that combines the latest elements of four publishers into tuples.
    public struct CombineLatest4<A, B, C, D>: Publisher where A: Publisher, B: Publisher, C: Publisher, D: Publisher, A.Failure == B.Failure, B.Failure == C.Failure, C.Failure == D.Failure {
        public typealias Output = (A.Output, B.Output, C.Output, D.Output)

        public typealias Failure = A.Failure

        public init(_ a: A, _ b: B, _ c: C, _ d: D) {
            self.a = a
            self.b = b
            self.c = c
            self.d = d
        }

        public let a: A

        public let b: B

        public let c: C

        public let d: D

        public func receive<S>(subscriber: S) where S: Subscriber, D.Failure == S.Failure, S.Input == (A.Output, B.Output, C.Output, D.Output) {
            let combination = CombineLatestSubscription<S>(downstream: subscriber, count: 4) { values in (values[0] as! A.Output, values[1] as! B.Output, values[2] as! C.Output, values[3] as! D.Output) }
            a.subscribe(CombineLatestSide<A.Output, S>(combination, 0))
            b.subscribe(CombineLatestSide<B.Output, S>(combination, 1))
            c.subscribe(CombineLatestSide<C.Output, S>(combination, 2))
            d.subscribe(CombineLatestSide<D.Output, S>(combination, 3))
            combination.start()
        }
    }
}

extension Publishers.CombineLatest: Equatable where A: Equatable, B: Equatable {
    public static func == (lhs: Publishers.CombineLatest<A, B>, rhs: Publishers.CombineLatest<A, B>) -> Bool {
        lhs.a == rhs.a && lhs.b == rhs.b
    }
}

extension Publishers.CombineLatest3: Equatable where A: Equatable, B: Equatable, C: Equatable {
    public static func == (lhs: Publishers.CombineLatest3<A, B, C>, rhs: Publishers.CombineLatest3<A, B, C>) -> Bool {
        lhs.a == rhs.a && lhs.b == rhs.b && lhs.c == rhs.c
    }
}

extension Publishers.CombineLatest4: Equatable where A: Equatable, B: Equatable, C: Equatable, D: Equatable {
    public static func == (lhs: Publishers.CombineLatest4<A, B, C, D>, rhs: Publishers.CombineLatest4<A, B, C, D>) -> Bool {
        lhs.a == rhs.a && lhs.b == rhs.b && lhs.c == rhs.c && lhs.d == rhs.d
    }
}

extension Publisher {
    /// Combines the latest elements of this publisher and the given ones through a closure.
    public func combineLatest<P, T>(_ other: P, _ transform: @escaping (Self.Output, P.Output) -> T) -> Publishers.Map<Publishers.CombineLatest<Self, P>, T> where P: Publisher, Self.Failure == P.Failure {
        Publishers.Map(upstream: Publishers.CombineLatest(self, other)) { transform($0.0, $0.1) }
    }

    /// Combines the latest elements of this publisher and the given ones into tuples.
    public func combineLatest<P>(_ other: P) -> Publishers.CombineLatest<Self, P> where P: Publisher, Self.Failure == P.Failure {
        Publishers.CombineLatest(self, other)
    }

    /// Combines the latest elements of this publisher and the given ones through a closure.
    public func combineLatest<P, Q, T>(_ publisher1: P, _ publisher2: Q, _ transform: @escaping (Self.Output, P.Output, Q.Output) -> T) -> Publishers.Map<Publishers.CombineLatest3<Self, P, Q>, T> where P: Publisher, Q: Publisher, Self.Failure == P.Failure, P.Failure == Q.Failure {
        Publishers.Map(upstream: Publishers.CombineLatest3(self, publisher1, publisher2)) { transform($0.0, $0.1, $0.2) }
    }

    /// Combines the latest elements of this publisher and the given ones into tuples.
    public func combineLatest<P, Q>(_ publisher1: P, _ publisher2: Q) -> Publishers.CombineLatest3<Self, P, Q> where P: Publisher, Q: Publisher, Self.Failure == P.Failure, P.Failure == Q.Failure {
        Publishers.CombineLatest3(self, publisher1, publisher2)
    }

    /// Combines the latest elements of this publisher and the given ones through a closure.
    public func combineLatest<P, Q, R, T>(_ publisher1: P, _ publisher2: Q, _ publisher3: R, _ transform: @escaping (Self.Output, P.Output, Q.Output, R.Output) -> T) -> Publishers.Map<Publishers.CombineLatest4<Self, P, Q, R>, T> where P: Publisher, Q: Publisher, R: Publisher, Self.Failure == P.Failure, P.Failure == Q.Failure, Q.Failure == R.Failure {
        Publishers.Map(upstream: Publishers.CombineLatest4(self, publisher1, publisher2, publisher3)) { transform($0.0, $0.1, $0.2, $0.3) }
    }

    /// Combines the latest elements of this publisher and the given ones into tuples.
    public func combineLatest<P, Q, R>(_ publisher1: P, _ publisher2: Q, _ publisher3: R) -> Publishers.CombineLatest4<Self, P, Q, R> where P: Publisher, Q: Publisher, R: Publisher, Self.Failure == P.Failure, P.Failure == Q.Failure, Q.Failure == R.Failure {
        Publishers.CombineLatest4(self, publisher1, publisher2, publisher3)
    }
}

/// What a combination subscribes to the publisher in place `index`; it hands every event to the
/// one `CombineLatestSubscription` it reports to.
final class CombineLatestSide<Input, Downstream>: Subscriber, CustomStringConvertible where Downstream: Subscriber {
    typealias Failure = Downstream.Failure

    private let combination: CombineLatestSubscription<Downstream>
    private let index: Int

    init(_ combination: CombineLatestSubscription<Downstream>, _ index: Int) {
        self.combination = combination
        self.index = index
    }

    func receive(subscription: any Subscription) {
        combination.receive(subscription: subscription, from: index)
    }

    func receive(_ input: Input) -> Subscribers.Demand {
        combination.receive(input, from: index)
    }

    func receive(completion: Subscribers.Completion<Failure>) {
        combination.receive(completion: completion, from: index)
    }

    var description: String {
        "CombineLatest"
    }
}

/// The subscription the downstream of a `combineLatest` receives once every publisher has been
/// subscribed to.
///
/// It keeps the latest element of each publisher and the demand the downstream requested and has
/// not yet received. An element is delivered, as the tuple of the latest elements, only when every
/// publisher has sent one and demand is left; otherwise it only replaces the one kept. An element
/// that arrives while the downstream is still receiving a tuple (pulled in by a request the
/// downstream makes from there) also only replaces the one kept, and uses up no demand. Requests go
/// to every publisher that handed over a subscription by then. The downstream is finished when all
/// publishers have finished, and fails, after the other publishers are cancelled, when one fails;
/// an end reached while the publishers are still being subscribed to waits for the downstream's
/// subscription. A `cancel()` cancels the publishers and stops elements and requests, not the end.
/// `lock` guards every stored variable.
final class CombineLatestSubscription<Downstream>: Subscription, CustomStringConvertible, CustomReflectable, CustomPlaygroundDisplayConvertible
where Downstream: Subscriber {
    private let downstream: Downstream
    private let combine: ([Any]) -> Downstream.Input
    private let lock = CombineLock()
    private var subscriptions: [(any Subscription)?]
    private var received: [Bool]
    private var buffers: [Any?]
    private var finished: [Bool]
    private var demand = Subscribers.Demand.none
    private var started = false
    private var cancelled = false
    private var ended = false
    private var delivering = false
    private var pending: Subscribers.Completion<Downstream.Failure>?

    init(downstream: Downstream, count: Int, combine: @escaping ([Any]) -> Downstream.Input) {
        self.downstream = downstream
        self.combine = combine
        subscriptions = Array(repeating: nil, count: count)
        received = Array(repeating: false, count: count)
        buffers = Array(repeating: nil, count: count)
        finished = Array(repeating: false, count: count)
    }

    /// Hands the downstream its subscription after every publisher was subscribed to, and then
    /// the end that was reached meanwhile.
    func start() {
        downstream.receive(subscription: self)
        let end = lock.withLock { () -> Subscribers.Completion<Downstream.Failure>? in
            started = true
            defer { pending = nil }
            return pending
        }
        if let end {
            downstream.receive(completion: end)
        }
    }

    fileprivate func receive(subscription: any Subscription, from index: Int) {
        let refused = lock.withLock { () -> Bool? in
            guard !ended else { return nil }
            guard !cancelled, !received[index] else { return true }
            received[index] = true
            if !finished[index] {
                subscriptions[index] = subscription
            }
            return false
        }
        if refused == true {
            subscription.cancel()
        }
    }

    fileprivate func receive(_ input: Any, from index: Int) -> Subscribers.Demand {
        let values = lock.withLock { () -> [Any]? in
            guard !ended, !cancelled, !finished[index] else { return nil }
            buffers[index] = input
            guard !delivering, demand > 0 else { return nil }
            let values = buffers.compactMap { $0 }
            guard values.count == buffers.count else { return nil }
            demand -= 1
            delivering = true
            return values
        }
        guard let values else { return .none }
        let more = downstream.receive(combine(values))
        lock.withLock {
            delivering = false
            demand += more
        }
        return more
    }

    fileprivate func receive(completion: Subscribers.Completion<Downstream.Failure>, from index: Int) {
        let outcome = lock.withLock { () -> (others: [any Subscription], deliver: Bool)? in
            guard !ended else { return nil }
            var others: [any Subscription] = []
            switch completion {
            case .finished:
                finished[index] = true
                subscriptions[index] = nil
                guard !finished.contains(false) else { return nil }
            case .failure:
                for place in subscriptions.indices where place != index {
                    if let subscription = subscriptions[place] { others.append(subscription) }
                }
            }
            ended = true
            subscriptions = Array(repeating: nil, count: subscriptions.count)
            if !started { pending = completion }
            return (others, started)
        }
        guard let outcome else { return }
        for subscription in outcome.others {
            subscription.cancel()
        }
        if outcome.deliver {
            downstream.receive(completion: completion)
        }
    }

    func request(_ demand: Subscribers.Demand) {
        let upstreams = lock.withLock { () -> [any Subscription] in
            guard !ended, !cancelled else { return [] }
            self.demand += demand
            return subscriptions.compactMap { $0 }
        }
        for upstream in upstreams {
            upstream.request(demand)
        }
    }

    func cancel() {
        let upstreams = lock.withLock { () -> [any Subscription] in
            guard !ended, !cancelled else { return [] }
            cancelled = true
            defer { subscriptions = Array(repeating: nil, count: subscriptions.count) }
            return subscriptions.compactMap { $0 }
        }
        for upstream in upstreams {
            upstream.cancel()
        }
    }

    var description: String {
        "CombineLatest"
    }

    var customMirror: Mirror {
        lock.withLock {
            Mirror(self, children: [
                "downstream": downstream,
                "upstreamSubscriptions": subscriptions,
                "demand": demand,
                "buffers": buffers,
            ])
        }
    }

    var playgroundDescription: Any {
        description
    }
}
