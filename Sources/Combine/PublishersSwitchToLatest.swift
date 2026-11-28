// SPDX-License-Identifier: Apache-2.0

extension Publishers {
    /// A publisher that republishes the elements of the publisher its upstream sent most recently.
    public struct SwitchToLatest<P, Upstream>: Publisher where P: Publisher, P == Upstream.Output, Upstream: Publisher, P.Failure == Upstream.Failure {
        public typealias Output = P.Output

        public typealias Failure = P.Failure

        public let upstream: Upstream

        public init(upstream: Upstream) {
            self.upstream = upstream
        }

        public func receive<S>(subscriber: S) where S: Subscriber, P.Output == S.Input, Upstream.Failure == S.Failure {
            let outer = SwitchToLatestSubscription<P, Upstream, S>(downstream: subscriber)
            subscriber.receive(subscription: outer)
            upstream.subscribe(outer)
        }
    }
}

extension Publisher where Failure == Output.Failure, Output: Publisher {
    /// Republishes the elements of the publisher this publisher sent most recently.
    public func switchToLatest() -> Publishers.SwitchToLatest<Self.Output, Self> {
        Publishers.SwitchToLatest(upstream: self)
    }
}

extension Publisher where Failure == Never, Output: Publisher {
    /// Republishes the elements of the publisher this publisher, which never fails, sent most recently.
    public func switchToLatest() -> Publishers.SwitchToLatest<Self.Output, Publishers.SetFailureType<Self, Self.Output.Failure>> {
        Publishers.SwitchToLatest(upstream: Publishers.SetFailureType<Self, Self.Output.Failure>(upstream: self))
    }
}

extension Publisher where Output: Publisher, Output.Failure == Never {
    /// Republishes the elements of the publisher, one that never fails, this publisher sent most recently.
    public func switchToLatest() -> Publishers.SwitchToLatest<Publishers.SetFailureType<Self.Output, Self.Failure>, Publishers.Map<Self, Publishers.SetFailureType<Self.Output, Self.Failure>>> {
        Publishers.SwitchToLatest(upstream: Publishers.Map(upstream: self) { Publishers.SetFailureType<Self.Output, Self.Failure>(upstream: $0) })
    }
}

extension Publisher where Failure == Never, Output: Publisher, Output.Failure == Never {
    /// Republishes the elements of the publisher this publisher sent most recently, where neither fails.
    public func switchToLatest() -> Publishers.SwitchToLatest<Self.Output, Self> {
        Publishers.SwitchToLatest(upstream: self)
    }
}

/// What a switchToLatest subscribes to its upstream; it is also the subscription its downstream
/// receives, before the upstream is subscribed to.
///
/// The upstream is asked for `.unlimited` and handed back nothing. Each inner publisher it sends
/// cancels the subscription of the one before and is subscribed to at once; only the latest is
/// listened to. That one is asked, when it hands over its subscription, for the downstream's
/// outstanding demand, and later requests of the downstream are passed on to it. The downstream
/// is finished once the upstream and the latest inner publisher have both finished, and fails at
/// the first failure of either, after the other is cancelled. Elements of the latest inner
/// publisher are passed on after its own `.finished` and after the upstream's failure as well, as
/// the simulator does, but not after its own failure. The process stops, as the simulator's does,
/// when the inner subscription that is current (handed over, not cancelled) sends an element
/// without demand, when the latest inner publisher completes before handing over its
/// subscription, and when the downstream requests no elements. `lock` guards every stored
/// variable.
final class SwitchToLatestSubscription<P, Upstream, Downstream>: Subscriber, Subscription, CustomStringConvertible, CustomReflectable, CustomPlaygroundDisplayConvertible
where P: Publisher, P == Upstream.Output, Upstream: Publisher, P.Failure == Upstream.Failure, Downstream: Subscriber, Downstream.Input == P.Output, Downstream.Failure == P.Failure {
    typealias Input = P
    typealias Failure = Upstream.Failure

    private let downstream: Downstream
    private let lock = CombineLock()
    private var upstream: (any Subscription)?
    private var upstreamFinished = false
    private var cancelled = false
    private var terminated = false
    private var demand = Subscribers.Demand.none
    private var latest: Int?
    private var nextIndex = 0
    private var inner: (any Subscription)?
    private var innerHandedOver = false
    private var innerActive = false
    private var innerCancelled = false

    init(downstream: Downstream) {
        self.downstream = downstream
    }

    func receive(subscription: any Subscription) {
        let accepted = lock.withLock { () -> Bool in
            guard upstream == nil, !cancelled else { return false }
            upstream = subscription
            return true
        }
        guard accepted else {
            subscription.cancel()
            return
        }
        subscription.request(.unlimited)
    }

    func receive(_ input: P) -> Subscribers.Demand {
        let switched = lock.withLock { () -> (previous: (any Subscription)?, index: Int)? in
            guard !cancelled, !terminated, !upstreamFinished else { return nil }
            defer {
                inner = nil
                nextIndex += 1
            }
            latest = nextIndex
            innerHandedOver = false
            innerCancelled = false
            innerActive = true
            return (inner, nextIndex)
        }
        guard let switched else { return .none }
        switched.previous?.cancel()
        input.subscribe(SwitchToLatestInner(parent: self, index: switched.index))
        return .none
    }

    func receive(completion: Subscribers.Completion<Upstream.Failure>) {
        switch completion {
        case .finished:
            let finish = lock.withLock { () -> Bool in
                guard !cancelled, !terminated else { return false }
                upstreamFinished = true
                guard !innerActive else { return false }
                terminated = true
                return true
            }
            if finish {
                downstream.receive(completion: .finished)
            }
        case .failure:
            let current = lock.withLock { () -> (any Subscription)?? in
                guard !cancelled, !terminated else { return nil }
                terminated = true
                innerCancelled = true
                defer { inner = nil }
                return .some(inner)
            }
            guard let current else { return }
            current?.cancel()
            downstream.receive(completion: completion)
        }
    }

    fileprivate func receive(subscription: any Subscription, from index: Int) {
        let ask = lock.withLock { () -> Subscribers.Demand? in
            guard !cancelled, index == latest, !innerHandedOver else { return nil }
            innerHandedOver = true
            inner = subscription
            return demand
        }
        guard let ask else {
            subscription.cancel()
            return
        }
        if ask > 0 {
            subscription.request(ask)
        }
    }

    fileprivate func receive(_ input: P.Output, from index: Int) -> Subscribers.Demand {
        let open = lock.withLock { () -> Bool? in
            guard !cancelled, index == latest else { return false }
            if demand == .unlimited { return true }
            guard demand > 0 else { return innerHandedOver && !innerCancelled ? nil : false }
            demand -= 1
            return true
        }
        guard let open else {
            preconditionFailure("SwitchToLatest: the current inner subscription sent a value without demand")
        }
        guard open else { return .none }
        let more = downstream.receive(input)
        lock.withLock { demand += more }
        return more
    }

    fileprivate func receive(completion: Subscribers.Completion<P.Failure>, from index: Int) {
        let early = lock.withLock { index == latest && !innerHandedOver }
        precondition(!early, "SwitchToLatest: the latest inner publisher completed before it handed over a subscription")
        switch completion {
        case .finished:
            let finish = lock.withLock { () -> Bool in
                guard !cancelled, !terminated, index == latest else { return false }
                innerActive = false
                inner = nil
                guard upstreamFinished else { return false }
                terminated = true
                return true
            }
            if finish {
                downstream.receive(completion: .finished)
            }
        case .failure:
            let source = lock.withLock { () -> (any Subscription)?? in
                guard !cancelled, !terminated, index == latest else { return nil }
                terminated = true
                innerActive = false
                inner = nil
                latest = nil
                return .some(upstream)
            }
            guard let source else { return }
            source?.cancel()
            downstream.receive(completion: completion)
        }
    }

    func request(_ demand: Subscribers.Demand) {
        precondition(demand > 0, "SwitchToLatest: a subscription request must be for at least one value")
        let current = lock.withLock { () -> (any Subscription)? in
            guard !cancelled, !terminated else { return nil }
            self.demand += demand
            return inner
        }
        current?.request(demand)
    }

    func cancel() {
        let subscriptions = lock.withLock { () -> [any Subscription] in
            guard !cancelled else { return [] }
            cancelled = true
            guard !terminated else { return [] }
            defer {
                inner = nil
                upstream = nil
            }
            return [inner, upstream].compactMap { $0 }
        }
        for subscription in subscriptions {
            subscription.cancel()
        }
    }

    var description: String {
        "SwitchToLatest"
    }

    var customMirror: Mirror {
        Mirror(self, children: [:])
    }

    var playgroundDescription: Any {
        description
    }
}

/// What a switchToLatest subscribes to one inner publisher; it hands every event to the
/// `SwitchToLatestSubscription` that made it, with the place of its publisher.
final class SwitchToLatestInner<P, Upstream, Downstream>: Subscriber, CustomStringConvertible, CustomReflectable, CustomPlaygroundDisplayConvertible
where P: Publisher, P == Upstream.Output, Upstream: Publisher, P.Failure == Upstream.Failure, Downstream: Subscriber, Downstream.Input == P.Output, Downstream.Failure == P.Failure {
    typealias Input = P.Output
    typealias Failure = P.Failure

    private let parent: SwitchToLatestSubscription<P, Upstream, Downstream>
    private let index: Int

    init(parent: SwitchToLatestSubscription<P, Upstream, Downstream>, index: Int) {
        self.parent = parent
        self.index = index
    }

    func receive(subscription: any Subscription) {
        parent.receive(subscription: subscription, from: index)
    }

    func receive(_ input: Input) -> Subscribers.Demand {
        parent.receive(input, from: index)
    }

    func receive(completion: Subscribers.Completion<Failure>) {
        parent.receive(completion: completion, from: index)
    }

    var description: String {
        "SwitchToLatest"
    }

    var customMirror: Mirror {
        Mirror(self, children: ["parentSubscription": parent])
    }

    var playgroundDescription: Any {
        description
    }
}
