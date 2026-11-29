// SPDX-License-Identifier: Apache-2.0

extension Publishers {
    /// A publisher that publishes the time between the events it receives from its upstream.
    public struct MeasureInterval<Upstream, Context>: Publisher where Upstream: Publisher, Context: Scheduler {
        public typealias Output = Context.SchedulerTimeType.Stride

        public typealias Failure = Upstream.Failure

        public let upstream: Upstream

        public let scheduler: Context

        public init(upstream: Upstream, scheduler: Context) {
            self.upstream = upstream
            self.scheduler = scheduler
        }

        public func receive<S>(subscriber: S) where S: Subscriber, Upstream.Failure == S.Failure, S.Input == Context.SchedulerTimeType.Stride {
            upstream.subscribe(MeasureIntervalSubscriber<Upstream.Output, S, Context>(downstream: subscriber, scheduler: scheduler))
        }
    }
}

extension Publisher {
    /// Publishes, for each element, the time on `scheduler` since the subscription or the element
    /// before; the options are not used, since the scheduler is only read.
    public func measureInterval<S>(using scheduler: S, options: S.SchedulerOptions? = nil) -> Publishers.MeasureInterval<Self, S> where S: Scheduler {
        Publishers.MeasureInterval(upstream: self, scheduler: scheduler)
    }
}

/// What `measureInterval(using:options:)` subscribes to its upstream; it is also the subscription
/// its downstream receives.
///
/// `now` is read when the subscription arrives and at each element; each element becomes the
/// distance from the instant read before to the one just read. Requests, the completion, and the
/// demand the downstream returns pass unchanged.
final class MeasureIntervalSubscriber<Input, Downstream, Context>: Subscriber, Subscription, CustomStringConvertible, CustomPlaygroundDisplayConvertible
where Downstream: Subscriber, Context: Scheduler, Downstream.Input == Context.SchedulerTimeType.Stride {
    typealias Failure = Downstream.Failure

    private let scheduler: Context
    private let lock = CombineLock()
    private var status = SubscriptionStatus.awaitingSubscription
    private var downstream: Downstream?
    private var last: Context.SchedulerTimeType?

    init(downstream: Downstream, scheduler: Context) {
        self.downstream = downstream
        self.scheduler = scheduler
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
        let start = scheduler.now
        let target = lock.withLock { () -> Downstream? in
            last = start
            return downstream
        }
        target?.receive(subscription: self)
    }

    func receive(_ input: Input) -> Subscribers.Demand {
        guard case .subscribed(let subscription) = lock.withLock({ status }) else { return .none }
        let now = scheduler.now
        let step = lock.withLock { () -> (Downstream, Context.SchedulerTimeType)? in
            guard let target = downstream, let previous = last else { return nil }
            last = now
            return (target, previous)
        }
        guard let (target, previous) = step else { return .none }
        let more = target.receive(previous.distance(to: now))
        if more > 0 {
            subscription.request(more)
        }
        return .none
    }

    func receive(completion: Subscribers.Completion<Failure>) {
        let target = lock.withLock { () -> Downstream? in
            guard case .subscribed = status else { return nil }
            status = .terminal
            let target = downstream
            downstream = nil
            return target
        }
        target?.receive(completion: completion)
    }

    func request(_ demand: Subscribers.Demand) {
        if case .subscribed(let subscription) = lock.withLock({ status }) {
            subscription.request(demand)
        }
    }

    func cancel() {
        let ended = lock.withLock { () -> (any Subscription)? in
            downstream = nil
            guard case .subscribed(let subscription) = status else { return nil }
            status = .terminal
            return subscription
        }
        ended?.cancel()
    }

    var description: String {
        "MeasureInterval"
    }

    var playgroundDescription: Any {
        description
    }
}
