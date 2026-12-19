// SPDX-License-Identifier: Apache-2.0

extension Publishers {
    public enum TimeGroupingStrategy<Context> where Context: Scheduler {
        case byTime(Context, Context.SchedulerTimeType.Stride)

        case byTimeOrCount(Context, Context.SchedulerTimeType.Stride, Int)
    }

    public struct CollectByTime<Upstream, Context>: Publisher where Upstream: Publisher, Context: Scheduler {
        public typealias Output = [Upstream.Output]

        public typealias Failure = Upstream.Failure

        public let upstream: Upstream

        public let strategy: Publishers.TimeGroupingStrategy<Context>

        public let options: Context.SchedulerOptions?

        public init(upstream: Upstream, strategy: Publishers.TimeGroupingStrategy<Context>, options: Context.SchedulerOptions?) {
            self.upstream = upstream
            self.strategy = strategy
            self.options = options
        }

        public func receive<S>(subscriber: S) where S: Subscriber, Upstream.Failure == S.Failure, S.Input == [Upstream.Output] {
            upstream.subscribe(TimeCollectSubscriber<Upstream.Output, S, Context>(downstream: subscriber, strategy: strategy, options: options))
        }
    }
}

extension Publisher {
    public func collect<S>(_ strategy: Publishers.TimeGroupingStrategy<S>, options: S.SchedulerOptions? = nil) -> Publishers.CollectByTime<Self, S> where S: Scheduler {
        Publishers.CollectByTime(upstream: self, strategy: strategy, options: options)
    }
}

private final class TimeCollectSubscriber<Element, Downstream: Subscriber, Context: Scheduler>: Subscriber, Subscription, CustomStringConvertible where Downstream.Input == [Element] {
    typealias Input = Element
    typealias Failure = Downstream.Failure

    private final class State {
        let lock = CombineLock()
        var status = SubscriptionStatus.awaitingSubscription
        var timer: (any Cancellable)?
        var demand = Subscribers.Demand.none
        var buffer: [Element] = []
    }

    private let downstream: Downstream
    private let scheduler: Context
    private let interval: Context.SchedulerTimeType.Stride
    private let count: Int?
    private let options: Context.SchedulerOptions?
    private let state = State()

    init(downstream: Downstream, strategy: Publishers.TimeGroupingStrategy<Context>, options: Context.SchedulerOptions?) {
        self.downstream = downstream
        self.options = options
        switch strategy {
        case .byTime(let scheduler, let interval):
            self.scheduler = scheduler
            self.interval = interval
            self.count = nil
        case .byTimeOrCount(let scheduler, let interval, let count):
            self.scheduler = scheduler
            self.interval = interval
            self.count = count
        }
    }

    var description: String { "CollectByTime" }

    func receive(subscription: any Subscription) {
        let accepted = state.lock.withLock {
            guard case .awaitingSubscription = state.status else { return false }
            state.status = .subscribed(subscription)
            return true
        }
        guard accepted else {
            subscription.cancel()
            return
        }
        let timer = scheduler.schedule(after: scheduler.now.advanced(by: interval), interval: interval,
                                       tolerance: scheduler.minimumTolerance, options: options) { [self] in
            tick()
        }
        let active = state.lock.withLock {
            guard case .subscribed = state.status else { return false }
            state.timer = timer
            return true
        }
        if active {
            downstream.receive(subscription: self)
        } else {
            timer.cancel()
        }
    }

    func request(_ demand: Subscribers.Demand) {
        let upstream = state.lock.withLock { () -> (any Subscription)? in
            guard case .subscribed(let subscription) = state.status else { return nil }
            precondition(demand > 0, "CollectByTime requires positive demand")
            if let count, demand != .unlimited {
                precondition(count >= 0, "CollectByTime requires a nonnegative count for finite demand")
            }
            state.demand += demand
            return subscription
        }
        guard let upstream else { return }
        // Finite time-only requests ask for one element, replenished by each received element.
        let amount = count.map { demand * $0 } ?? (demand == .unlimited ? .unlimited : .max(1))
        upstream.request(amount)
    }

    func receive(_ input: Element) -> Subscribers.Demand {
        let result = state.lock.withLock { () -> (Subscribers.Demand, [Element]?) in
            guard case .subscribed = state.status else { return (.none, nil) }
            state.buffer.append(input)
            guard let count else { return (.max(1), nil) }
            guard state.buffer.count >= count, state.demand > 0 else { return (.none, nil) }
            return (.none, takeGroup())
        }
        if let group = result.1 {
            scheduler.schedule(options: options) { [self] in deliverFullGroup(group) }
        }
        return result.0
    }

    // The state lock is held. Reserve demand before exposing a group to downstream or the scheduler.
    private func takeGroup() -> [Element] {
        state.demand -= 1
        let group = state.buffer
        state.buffer = []
        return group
    }

    private func tick() {
        let group = state.lock.withLock { () -> [Element]? in
            guard case .subscribed = state.status, state.demand > 0, !state.buffer.isEmpty else { return nil }
            return takeGroup()
        }
        guard let group else { return }
        let more = downstream.receive(group)
        state.lock.withLock {
            if case .subscribed = state.status { state.demand += more }
        }
    }

    private func deliverFullGroup(_ group: [Element]) {
        // Scheduled full groups survive termination. Returned demand replenishes upstream
        // element requests, without increasing the available group demand.
        let more = downstream.receive(group)
        guard more > 0, let count else { return }
        let upstream = state.lock.withLock { () -> (any Subscription)? in
            guard case .subscribed(let subscription) = state.status else { return nil }
            return subscription
        }
        upstream?.request(more * count)
    }

    func receive(completion: Subscribers.Completion<Failure>) {
        let end = state.lock.withLock { () -> (any Subscription, (any Cancellable)?, [Element])? in
            guard case .subscribed(let subscription) = state.status else { return nil }
            state.status = .terminal
            let timer = state.timer
            state.timer = nil
            let group = state.buffer
            state.buffer = []
            return (subscription, timer, group)
        }
        guard let (subscription, timer, group) = end else { return }
        withExtendedLifetime(subscription) {}
        timer?.cancel()
        if case .finished = completion, !group.isEmpty {
            scheduler.schedule(options: options) { [downstream] in _ = downstream.receive(group) }
        }
        scheduler.schedule(options: options) { [downstream] in downstream.receive(completion: completion) }
    }

    func cancel() {
        let end = state.lock.withLock { () -> (any Subscription, (any Cancellable)?, [Element])? in
            guard case .subscribed(let subscription) = state.status else { return nil }
            state.status = .terminal
            let group = state.buffer
            state.buffer = []
            let timer = state.timer
            state.timer = nil
            return (subscription, timer, group)
        }
        guard let (subscription, timer, group) = end else { return }
        withExtendedLifetime(group) {}
        subscription.cancel()
        timer?.cancel()
    }
}
