// SPDX-License-Identifier: Apache-2.0

extension Publishers {
    /// A publisher that turns each element of its upstream into a publisher and republishes the elements of those publishers.
    public struct FlatMap<NewPublisher, Upstream>: Publisher where NewPublisher: Publisher, Upstream: Publisher, NewPublisher.Failure == Upstream.Failure {
        public typealias Output = NewPublisher.Output

        public typealias Failure = Upstream.Failure

        public let upstream: Upstream

        public let maxPublishers: Subscribers.Demand

        public let transform: (Upstream.Output) -> NewPublisher

        public init(upstream: Upstream, maxPublishers: Subscribers.Demand, transform: @escaping (Upstream.Output) -> NewPublisher) {
            self.upstream = upstream
            self.maxPublishers = maxPublishers
            self.transform = transform
        }

        public func receive<S>(subscriber: S) where S: Subscriber, NewPublisher.Output == S.Input, Upstream.Failure == S.Failure {
            let outer = FlatMapSubscription<NewPublisher, Upstream, S>(downstream: subscriber, maxPublishers: maxPublishers, transform: transform)
            subscriber.receive(subscription: outer)
            upstream.subscribe(outer)
        }
    }
}

extension Publisher {
    /// Turns each element into a publisher of the same failure and republishes the elements of at most `maxPublishers` of them at a time.
    public func flatMap<T, P>(maxPublishers: Subscribers.Demand = .unlimited, _ transform: @escaping (Self.Output) -> P) -> Publishers.FlatMap<P, Self> where T == P.Output, P: Publisher, Self.Failure == P.Failure {
        Publishers.FlatMap(upstream: self, maxPublishers: maxPublishers, transform: transform)
    }

    /// Turns each element into a publisher that never fails and republishes the elements of at most `maxPublishers` of them at a time.
    public func flatMap<P>(maxPublishers: Subscribers.Demand = .unlimited, _ transform: @escaping (Self.Output) -> P) -> Publishers.FlatMap<Publishers.SetFailureType<P, Self.Failure>, Self> where P: Publisher, P.Failure == Never {
        Publishers.FlatMap(upstream: self, maxPublishers: maxPublishers) { Publishers.SetFailureType<P, Self.Failure>(upstream: transform($0)) }
    }
}

extension Publisher where Failure == Never {
    /// Turns each element of a publisher that never fails into a publisher that may fail and republishes the elements of at most `maxPublishers` of them at a time.
    public func flatMap<P>(maxPublishers: Subscribers.Demand = .unlimited, _ transform: @escaping (Self.Output) -> P) -> Publishers.FlatMap<P, Publishers.SetFailureType<Self, P.Failure>> where P: Publisher {
        Publishers.FlatMap(upstream: Publishers.SetFailureType<Self, P.Failure>(upstream: self), maxPublishers: maxPublishers, transform: transform)
    }

    /// Turns each element of a publisher that never fails into a publisher that never fails and republishes the elements of at most `maxPublishers` of them at a time.
    public func flatMap<P>(maxPublishers: Subscribers.Demand = .unlimited, _ transform: @escaping (Self.Output) -> P) -> Publishers.FlatMap<P, Self> where P: Publisher, P.Failure == Never {
        Publishers.FlatMap(upstream: self, maxPublishers: maxPublishers, transform: transform)
    }
}

/// What a flatMap subscribes to its upstream; it is also the subscription its downstream receives,
/// before the upstream is subscribed to.
///
/// The upstream is asked for `maxPublishers` once, and for one more element each time an inner
/// publisher finishes unless the limit is `.unlimited`; it is handed back nothing. Every element
/// of the upstream is turned into an inner publisher at once, whatever the limit. An inner
/// publisher is asked for `.unlimited` while the downstream's demand is unlimited and for one
/// element otherwise; an element that finds demand is passed on, and the inner publisher handed
/// back one more under finite demand; one that finds none is kept, in the order of arrival, until
/// a request passes it on. While a request passes kept elements on, an element that arrives is
/// kept behind them. Under finite demand the request asks the publisher of each element for one
/// more as soon as it has passed the element on; under unlimited demand it passes on everything
/// kept first and then asks those publishers for `.unlimited`, in the order they were made. An
/// inner publisher counts as live
/// from its subscribing until its completion, and again once it hands over a subscription after
/// that; an inner completion asks the upstream for one more only while the upstream has not
/// finished. The downstream is finished once the upstream has finished, no inner publisher is
/// live, and nothing is kept; it fails at the first failure, after the other inner publishers
/// that handed over a subscription are cancelled. `cancel()` cancels those inner publishers and
/// then the upstream. An inner publisher that hands over its subscription after a cancellation or
/// a failure is still asked for elements, and elements of inner publishers are passed on after a
/// completion as well, as the simulator does. A request for no elements stops the process, as the
/// simulator's does. `lock` guards every stored variable but the constants.
final class FlatMapSubscription<NewPublisher, Upstream, Downstream>: Subscriber, Subscription, CustomStringConvertible, CustomReflectable, CustomPlaygroundDisplayConvertible
where NewPublisher: Publisher, Upstream: Publisher, NewPublisher.Failure == Upstream.Failure, Downstream: Subscriber, Downstream.Input == NewPublisher.Output, Downstream.Failure == Upstream.Failure {
    typealias Input = Upstream.Output
    typealias Failure = Upstream.Failure

    private let downstream: Downstream
    private let maxPublishers: Subscribers.Demand
    private let transform: (Upstream.Output) -> NewPublisher
    private let lock = CombineLock()
    private var upstream: (any Subscription)?
    private var upstreamFinished = false
    private var cancelled = false
    private var terminated = false
    private var demand = Subscribers.Demand.none
    private var inners: [Int: any Subscription] = [:]
    private var live: Set<Int> = []
    private var nextIndex = 0
    private var kept: [(index: Int, element: NewPublisher.Output)] = []
    private var draining = false

    init(downstream: Downstream, maxPublishers: Subscribers.Demand, transform: @escaping (Upstream.Output) -> NewPublisher) {
        self.downstream = downstream
        self.maxPublishers = maxPublishers
        self.transform = transform
    }

    /// Marks the end if the upstream has finished and nothing is left; the caller holds `lock`.
    private func takeFinish() -> Bool {
        guard !terminated, upstreamFinished, live.isEmpty, kept.isEmpty else { return false }
        terminated = true
        return true
    }

    /// Takes the inner subscriptions in the order they were made, leaving none; the caller holds `lock`.
    private func takeInners(except index: Int? = nil) -> [any Subscription] {
        defer {
            inners.removeAll()
            live.removeAll()
        }
        return inners.keys.sorted().filter { $0 != index }.compactMap { inners[$0] }
    }

    func receive(subscription: any Subscription) {
        let accepted = lock.withLock { () -> Bool in
            guard upstream == nil, !cancelled, !terminated, !upstreamFinished else { return false }
            upstream = subscription
            return true
        }
        guard accepted else {
            subscription.cancel()
            return
        }
        subscription.request(maxPublishers)
    }

    func receive(_ input: Upstream.Output) -> Subscribers.Demand {
        let index = lock.withLock { () -> Int? in
            guard !cancelled, !terminated else { return nil }
            defer { nextIndex += 1 }
            live.insert(nextIndex)
            return nextIndex
        }
        guard let index else { return .none }
        transform(input).subscribe(FlatMapInner(parent: self, index: index))
        return .none
    }

    func receive(completion: Subscribers.Completion<Upstream.Failure>) {
        switch completion {
        case .finished:
            let finish = lock.withLock { () -> Bool in
                guard !cancelled, !terminated else { return false }
                upstreamFinished = true
                return takeFinish()
            }
            if finish {
                downstream.receive(completion: .finished)
            }
        case .failure:
            let others = lock.withLock { () -> [any Subscription]? in
                guard !cancelled, !terminated else { return nil }
                terminated = true
                kept.removeAll()
                return takeInners()
            }
            guard let others else { return }
            for other in others {
                other.cancel()
            }
            downstream.receive(completion: completion)
        }
    }

    fileprivate func receive(subscription: any Subscription, from index: Int) {
        let ask = lock.withLock { () -> Subscribers.Demand in
            inners[index] = subscription
            live.insert(index)
            return demand == .unlimited ? .unlimited : .max(1)
        }
        subscription.request(ask)
    }

    fileprivate func receive(_ input: NewPublisher.Output, from index: Int) -> Subscribers.Demand {
        let outcome = lock.withLock { () -> MergeElementOutcome in
            guard !draining, demand > 0 else {
                kept.append((index, input))
                return .kept
            }
            if demand == .unlimited { return .unlimited }
            demand -= 1
            return .counted
        }
        switch outcome {
        case .kept:
            return .none
        case .unlimited:
            _ = downstream.receive(input)
            return .none
        case .counted:
            let more = downstream.receive(input)
            lock.withLock { demand += more }
            return .max(1)
        }
    }

    fileprivate func receive(completion: Subscribers.Completion<Upstream.Failure>, from index: Int) {
        switch completion {
        case .finished:
            let (finish, more) = lock.withLock { () -> (Bool, (any Subscription)?) in
                guard !cancelled, !terminated else { return (false, nil) }
                inners[index] = nil
                live.remove(index)
                if takeFinish() { return (true, nil) }
                return (false, maxPublishers == .unlimited || upstreamFinished ? nil : upstream)
            }
            if finish {
                downstream.receive(completion: .finished)
            } else if let more {
                more.request(.max(1))
            }
        case .failure:
            let others = lock.withLock { () -> [any Subscription]? in
                guard !cancelled, !terminated else { return nil }
                terminated = true
                kept.removeAll()
                return takeInners(except: index)
            }
            guard let others else { return }
            for other in others {
                other.cancel()
            }
            downstream.receive(completion: completion)
        }
    }

    func request(_ demand: Subscribers.Demand) {
        precondition(demand > 0, "FlatMap: a subscription request must be for at least one value")
        let drains = lock.withLock { () -> Bool in
            guard !cancelled, !terminated else { return false }
            self.demand += demand
            guard !draining else { return false }
            draining = true
            return true
        }
        guard drains else { return }
        var drained: Set<Int> = []
        while let next = lock.withLock({ () -> (index: Int, element: NewPublisher.Output, unlimited: Bool)? in
            guard !terminated, self.demand > 0, !kept.isEmpty else {
                draining = false
                return nil
            }
            let unlimited = self.demand == .unlimited
            if !unlimited {
                self.demand -= 1
            }
            let first = kept.removeFirst()
            return (first.index, first.element, unlimited)
        }) {
            let more = downstream.receive(next.element)
            if next.unlimited {
                drained.insert(next.index)
                continue
            }
            let inner = lock.withLock { () -> (any Subscription)? in
                self.demand += more
                return inners[next.index]
            }
            inner?.request(.max(1))
        }
        for index in drained.sorted() {
            lock.withLock { inners[index] }?.request(.unlimited)
        }
        if lock.withLock({ takeFinish() }) {
            downstream.receive(completion: .finished)
        }
    }

    func cancel() {
        let subscriptions = lock.withLock { () -> [any Subscription] in
            guard !cancelled else { return [] }
            cancelled = true
            guard !terminated else { return [] }
            defer { upstream = nil }
            return takeInners() + [upstream].compactMap { $0 }
        }
        for subscription in subscriptions {
            subscription.cancel()
        }
    }

    var description: String {
        "FlatMap"
    }

    var customMirror: Mirror {
        Mirror(self, children: [:])
    }

    var playgroundDescription: Any {
        description
    }
}

/// What a flatMap subscribes to one inner publisher; it hands every event to the
/// `FlatMapSubscription` that made it, with the place of its publisher.
final class FlatMapInner<NewPublisher, Upstream, Downstream>: Subscriber, CustomStringConvertible, CustomReflectable, CustomPlaygroundDisplayConvertible
where NewPublisher: Publisher, Upstream: Publisher, NewPublisher.Failure == Upstream.Failure, Downstream: Subscriber, Downstream.Input == NewPublisher.Output, Downstream.Failure == Upstream.Failure {
    typealias Input = NewPublisher.Output
    typealias Failure = NewPublisher.Failure

    private let parent: FlatMapSubscription<NewPublisher, Upstream, Downstream>
    private let index: Int

    init(parent: FlatMapSubscription<NewPublisher, Upstream, Downstream>, index: Int) {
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
        "FlatMap"
    }

    var customMirror: Mirror {
        Mirror(self, children: ["parentSubscription": parent])
    }

    var playgroundDescription: Any {
        description
    }
}
