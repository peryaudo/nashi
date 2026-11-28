// SPDX-License-Identifier: Apache-2.0

extension Publishers {
    /// A publisher that pairs up the elements of two publishers into tuples, oldest first.
    public struct Zip<A, B>: Publisher where A: Publisher, B: Publisher, A.Failure == B.Failure {
        public typealias Output = (A.Output, B.Output)

        public typealias Failure = A.Failure

        public init(_ a: A, _ b: B) {
            self.a = a
            self.b = b
        }

        public let a: A

        public let b: B

        public func receive<S>(subscriber: S) where S: Subscriber, B.Failure == S.Failure, S.Input == (A.Output, B.Output) {
            let zipper = ZipSubscription<S>(downstream: subscriber, count: 2) { values in (values[0] as! A.Output, values[1] as! B.Output) }
            a.subscribe(ZipSide<A.Output, S>(zipper, 0))
            b.subscribe(ZipSide<B.Output, S>(zipper, 1))
            zipper.start()
        }
    }

    /// A publisher that pairs up the elements of three publishers into tuples, oldest first.
    public struct Zip3<A, B, C>: Publisher where A: Publisher, B: Publisher, C: Publisher, A.Failure == B.Failure, B.Failure == C.Failure {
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
            let zipper = ZipSubscription<S>(downstream: subscriber, count: 3) { values in (values[0] as! A.Output, values[1] as! B.Output, values[2] as! C.Output) }
            a.subscribe(ZipSide<A.Output, S>(zipper, 0))
            b.subscribe(ZipSide<B.Output, S>(zipper, 1))
            c.subscribe(ZipSide<C.Output, S>(zipper, 2))
            zipper.start()
        }
    }

    /// A publisher that pairs up the elements of four publishers into tuples, oldest first.
    public struct Zip4<A, B, C, D>: Publisher where A: Publisher, B: Publisher, C: Publisher, D: Publisher, A.Failure == B.Failure, B.Failure == C.Failure, C.Failure == D.Failure {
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
            let zipper = ZipSubscription<S>(downstream: subscriber, count: 4) { values in (values[0] as! A.Output, values[1] as! B.Output, values[2] as! C.Output, values[3] as! D.Output) }
            a.subscribe(ZipSide<A.Output, S>(zipper, 0))
            b.subscribe(ZipSide<B.Output, S>(zipper, 1))
            c.subscribe(ZipSide<C.Output, S>(zipper, 2))
            d.subscribe(ZipSide<D.Output, S>(zipper, 3))
            zipper.start()
        }
    }
}

extension Publishers.Zip: Equatable where A: Equatable, B: Equatable {
    public static func == (lhs: Publishers.Zip<A, B>, rhs: Publishers.Zip<A, B>) -> Bool {
        lhs.a == rhs.a && lhs.b == rhs.b
    }
}

extension Publishers.Zip3: Equatable where A: Equatable, B: Equatable, C: Equatable {
    public static func == (lhs: Publishers.Zip3<A, B, C>, rhs: Publishers.Zip3<A, B, C>) -> Bool {
        lhs.a == rhs.a && lhs.b == rhs.b && lhs.c == rhs.c
    }
}

extension Publishers.Zip4: Equatable where A: Equatable, B: Equatable, C: Equatable, D: Equatable {
    public static func == (lhs: Publishers.Zip4<A, B, C, D>, rhs: Publishers.Zip4<A, B, C, D>) -> Bool {
        lhs.a == rhs.a && lhs.b == rhs.b && lhs.c == rhs.c && lhs.d == rhs.d
    }
}

extension Publisher {
    /// Pairs up the elements of this publisher and the given ones, oldest first, into tuples.
    public func zip<P>(_ other: P) -> Publishers.Zip<Self, P> where P: Publisher, Self.Failure == P.Failure {
        Publishers.Zip(self, other)
    }

    /// Pairs up the elements of this publisher and the given ones, oldest first, through a closure.
    public func zip<P, T>(_ other: P, _ transform: @escaping (Self.Output, P.Output) -> T) -> Publishers.Map<Publishers.Zip<Self, P>, T> where P: Publisher, Self.Failure == P.Failure {
        Publishers.Map(upstream: Publishers.Zip(self, other)) { transform($0.0, $0.1) }
    }

    /// Pairs up the elements of this publisher and the given ones, oldest first, into tuples.
    public func zip<P, Q>(_ publisher1: P, _ publisher2: Q) -> Publishers.Zip3<Self, P, Q> where P: Publisher, Q: Publisher, Self.Failure == P.Failure, P.Failure == Q.Failure {
        Publishers.Zip3(self, publisher1, publisher2)
    }

    /// Pairs up the elements of this publisher and the given ones, oldest first, through a closure.
    public func zip<P, Q, T>(_ publisher1: P, _ publisher2: Q, _ transform: @escaping (Self.Output, P.Output, Q.Output) -> T) -> Publishers.Map<Publishers.Zip3<Self, P, Q>, T> where P: Publisher, Q: Publisher, Self.Failure == P.Failure, P.Failure == Q.Failure {
        Publishers.Map(upstream: Publishers.Zip3(self, publisher1, publisher2)) { transform($0.0, $0.1, $0.2) }
    }

    /// Pairs up the elements of this publisher and the given ones, oldest first, into tuples.
    public func zip<P, Q, R>(_ publisher1: P, _ publisher2: Q, _ publisher3: R) -> Publishers.Zip4<Self, P, Q, R> where P: Publisher, Q: Publisher, R: Publisher, Self.Failure == P.Failure, P.Failure == Q.Failure, Q.Failure == R.Failure {
        Publishers.Zip4(self, publisher1, publisher2, publisher3)
    }

    /// Pairs up the elements of this publisher and the given ones, oldest first, through a closure.
    public func zip<P, Q, R, T>(_ publisher1: P, _ publisher2: Q, _ publisher3: R, _ transform: @escaping (Self.Output, P.Output, Q.Output, R.Output) -> T) -> Publishers.Map<Publishers.Zip4<Self, P, Q, R>, T> where P: Publisher, Q: Publisher, R: Publisher, Self.Failure == P.Failure, P.Failure == Q.Failure, Q.Failure == R.Failure {
        Publishers.Map(upstream: Publishers.Zip4(self, publisher1, publisher2, publisher3)) { transform($0.0, $0.1, $0.2, $0.3) }
    }
}

/// What a zip subscribes to the publisher in place `index`; it hands every event to the one
/// `ZipSubscription` it reports to.
final class ZipSide<Input, Downstream>: Subscriber, CustomStringConvertible, CustomReflectable, CustomPlaygroundDisplayConvertible
where Downstream: Subscriber {
    typealias Failure = Downstream.Failure

    private let zipper: ZipSubscription<Downstream>
    private let index: Int

    init(_ zipper: ZipSubscription<Downstream>, _ index: Int) {
        self.zipper = zipper
        self.index = index
    }

    func receive(subscription: any Subscription) {
        zipper.receive(subscription: subscription, from: index)
    }

    func receive(_ input: Input) -> Subscribers.Demand {
        zipper.receive(input, from: index)
    }

    func receive(completion: Subscribers.Completion<Failure>) {
        zipper.receive(completion: completion, from: index)
    }

    var description: String {
        "Zip"
    }

    var customMirror: Mirror {
        Mirror(self, children: ["parentSubscription": zipper])
    }

    var playgroundDescription: Any {
        description
    }
}

/// What a zip does with a subscription a publisher hands over: cancels it, drops it after the
/// end, keeps it, or keeps it as the last one and hands the downstream its subscription.
enum ZipSubscriptionOutcome {
    case refuse, ignore, keep, start
}

/// The subscription the downstream of a `zip` receives once every publisher handed over one.
///
/// It keeps, for each publisher, the elements not yet used, and delivers the oldest of each as a
/// tuple as soon as every publisher has one, whatever the downstream requested; the demand the
/// downstream returns for it is requested from the other publishers and handed back to the one
/// that sent the element. Requests go to every publisher. When a publisher has finished and none
/// of its elements is left, the others are cancelled and the downstream is finished; when one
/// fails, all are cancelled and the downstream fails. A failure before every publisher handed
/// over a subscription, and an end reached while the publishers are still being subscribed to,
/// wait for the last subscription. A `cancel()` cancels the publishers and stops everything.
/// `lock` guards every stored variable.
final class ZipSubscription<Downstream>: Subscription, CustomStringConvertible, CustomReflectable, CustomPlaygroundDisplayConvertible
where Downstream: Subscriber {
    private let downstream: Downstream
    private let combine: ([Any]) -> Downstream.Input
    private let lock = CombineLock()
    private var subscriptions: [(any Subscription)?]
    private var received: [Bool]
    private var queues: [[Any]]
    private var finished: [Bool]
    private var subscribing = true
    private var subscribed = false
    private var cancelled = false
    private var ended = false
    private var pending: Subscribers.Completion<Downstream.Failure>?

    init(downstream: Downstream, count: Int, combine: @escaping ([Any]) -> Downstream.Input) {
        self.downstream = downstream
        self.combine = combine
        subscriptions = Array(repeating: nil, count: count)
        received = Array(repeating: false, count: count)
        queues = Array(repeating: [], count: count)
        finished = Array(repeating: false, count: count)
    }

    /// Called once every publisher was subscribed to: an end that waited only for that is
    /// passed on now.
    func start() {
        let upstreams = lock.withLock { () -> [any Subscription]? in
            subscribing = false
            guard !subscribed, case .finished? = pending else { return nil }
            pending = nil
            return end()
        }
        if let upstreams {
            finish(.finished, cancelling: upstreams)
        }
    }

    /// Marks the end and takes the subscriptions to cancel; the caller holds `lock`.
    private func end() -> [any Subscription] {
        ended = true
        defer { subscriptions = Array(repeating: nil, count: subscriptions.count) }
        return subscriptions.compactMap { $0 }
    }

    /// Decides what an end does now: nothing while it has to wait, or the subscriptions to cancel
    /// before it is passed on. The caller holds `lock`.
    private func decide(_ completion: Subscribers.Completion<Downstream.Failure>) -> [any Subscription]? {
        let waits: Bool
        switch completion {
        case .finished: waits = !subscribed && subscribing
        case .failure: waits = !subscribed
        }
        if waits {
            pending = completion
            return nil
        }
        return end()
    }

    private func finish(_ completion: Subscribers.Completion<Downstream.Failure>, cancelling upstreams: [any Subscription]) {
        for upstream in upstreams {
            upstream.cancel()
        }
        downstream.receive(completion: completion)
    }

    private var open: Bool {
        !ended && !cancelled && pending == nil
    }

    fileprivate func receive(subscription: any Subscription, from index: Int) {
        let outcome = lock.withLock { () -> ZipSubscriptionOutcome in
            if received[index] || cancelled { return .refuse }
            if ended { return .ignore }
            received[index] = true
            if !finished[index] {
                subscriptions[index] = subscription
            }
            guard !received.contains(false) else { return .keep }
            subscribed = true
            return .start
        }
        switch outcome {
        case .refuse:
            subscription.cancel()
        case .ignore, .keep:
            break
        case .start:
            downstream.receive(subscription: self)
            let end = lock.withLock { () -> (Subscribers.Completion<Downstream.Failure>, [any Subscription])? in
                guard let completion = pending else { return nil }
                pending = nil
                return (completion, self.end())
            }
            if let end {
                subscription.cancel()
                finish(end.0, cancelling: end.1)
            }
        }
    }

    fileprivate func receive(_ input: Any, from index: Int) -> Subscribers.Demand {
        let values = lock.withLock { () -> [Any]? in
            guard open, !finished[index] else { return nil }
            queues[index].append(input)
            guard !queues.contains(where: { $0.isEmpty }) else { return nil }
            return queues.indices.map { queues[$0].removeFirst() }
        }
        guard let values else { return .none }
        let more = downstream.receive(combine(values))
        let others = lock.withLock { () -> [any Subscription] in
            guard open, more > 0 else { return [] }
            return subscriptions.indices.filter { $0 != index }.compactMap { subscriptions[$0] }
        }
        for other in others {
            other.request(more)
        }
        let upstreams = lock.withLock { () -> [any Subscription]? in
            guard open, queues.indices.contains(where: { finished[$0] && queues[$0].isEmpty }) else { return nil }
            return decide(.finished)
        }
        if let upstreams {
            finish(.finished, cancelling: upstreams)
        }
        return more
    }

    fileprivate func receive(completion: Subscribers.Completion<Downstream.Failure>, from index: Int) {
        let upstreams = lock.withLock { () -> [any Subscription]? in
            guard open else { return nil }
            if case .finished = completion {
                finished[index] = true
                subscriptions[index] = nil
                guard queues[index].isEmpty else { return nil }
            }
            return decide(completion)
        }
        if let upstreams {
            finish(completion, cancelling: upstreams)
        }
    }

    func request(_ demand: Subscribers.Demand) {
        let upstreams = lock.withLock { () -> [any Subscription] in
            guard open else { return [] }
            return subscriptions.compactMap { $0 }
        }
        for upstream in upstreams {
            upstream.request(demand)
        }
    }

    func cancel() {
        let upstreams = lock.withLock { () -> [any Subscription] in
            guard open else { return [] }
            cancelled = true
            defer { subscriptions = Array(repeating: nil, count: subscriptions.count) }
            return subscriptions.compactMap { $0 }
        }
        for upstream in upstreams {
            upstream.cancel()
        }
    }

    var description: String {
        "Zip"
    }

    var customMirror: Mirror {
        Mirror(self, children: [:])
    }

    var playgroundDescription: Any {
        description
    }
}
