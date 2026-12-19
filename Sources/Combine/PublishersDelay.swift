// SPDX-License-Identifier: Apache-2.0

extension Publishers {
    /// A publisher that delivers what its upstream sends after a given length of time.
    public struct Delay<Upstream, Context>: Publisher where Upstream: Publisher, Context: Scheduler {
        public typealias Output = Upstream.Output

        public typealias Failure = Upstream.Failure

        public let upstream: Upstream

        public let interval: Context.SchedulerTimeType.Stride

        public let tolerance: Context.SchedulerTimeType.Stride

        public let scheduler: Context

        public let options: Context.SchedulerOptions?

        public init(upstream: Upstream, interval: Context.SchedulerTimeType.Stride, tolerance: Context.SchedulerTimeType.Stride, scheduler: Context, options: Context.SchedulerOptions? = nil) {
            self.upstream = upstream
            self.interval = interval
            self.tolerance = tolerance
            self.scheduler = scheduler
            self.options = options
        }

        public func receive<S>(subscriber: S) where S: Subscriber, Upstream.Failure == S.Failure, Upstream.Output == S.Input {
            upstream.subscribe(DelaySubscriber(downstream: subscriber, interval: interval, tolerance: tolerance, scheduler: scheduler, options: options))
        }
    }
}

extension Publisher {
    /// Delivers elements and the completion `interval` later on `scheduler`; without a tolerance
    /// the scheduler's minimum tolerance is taken.
    public func delay<S>(for interval: S.SchedulerTimeType.Stride, tolerance: S.SchedulerTimeType.Stride? = nil, scheduler: S, options: S.SchedulerOptions? = nil) -> Publishers.Delay<Self, S> where S: Scheduler {
        Publishers.Delay(upstream: self, interval: interval, tolerance: tolerance ?? scheduler.minimumTolerance, scheduler: scheduler, options: options)
    }
}

/// What `delay(for:tolerance:scheduler:options:)` subscribes to its upstream; it is also the
/// subscription its downstream receives.
///
/// The subscription and the downstream's requests pass at once. Each element and the completion
/// is scheduled by itself `interval` after `now`; an element's action delivers whenever it runs
/// while the downstream is retained. Cancellation before upstream completion releases the
/// downstream; after upstream completion, the scheduled actions deliver normally.
final class DelaySubscriber<Downstream, Context>: Subscriber, Subscription, CustomStringConvertible, CustomPlaygroundDisplayConvertible
where Downstream: Subscriber, Context: Scheduler {
    typealias Input = Downstream.Input
    typealias Failure = Downstream.Failure

    private let interval: Context.SchedulerTimeType.Stride
    private let tolerance: Context.SchedulerTimeType.Stride
    private let scheduler: Context
    private let options: Context.SchedulerOptions?
    private let lock = CombineLock()
    private var status = SubscriptionStatus.awaitingSubscription
    private var downstream: Downstream?

    init(downstream: Downstream, interval: Context.SchedulerTimeType.Stride, tolerance: Context.SchedulerTimeType.Stride, scheduler: Context, options: Context.SchedulerOptions?) {
        self.downstream = downstream
        self.interval = interval
        self.tolerance = tolerance
        self.scheduler = scheduler
        self.options = options
    }

    func receive(subscription: any Subscription) {
        let target = lock.withLock { () -> Downstream? in
            guard case .awaitingSubscription = status else { return nil }
            status = .subscribed(subscription)
            return downstream
        }
        guard let target else {
            subscription.cancel()
            return
        }
        target.receive(subscription: self)
    }

    func receive(_ input: Input) -> Subscribers.Demand {
        let active = lock.withLock { () -> Bool in
            guard case .subscribed = status else { return false }
            return true
        }
        guard active else { return .none }
        later { [self] in
            guard let target = lock.withLock({ downstream }) else { return }
            let more = target.receive(input)
            guard more > 0 else { return }
            if case .subscribed(let subscription) = lock.withLock({ status }) {
                subscription.request(more)
            }
        }
        return .none
    }

    func receive(completion: Subscribers.Completion<Failure>) {
        let active = lock.withLock { () -> Bool in
            guard case .subscribed = status else { return false }
            status = .terminal
            return true
        }
        guard active else { return }
        later { [self] in
            let target = lock.withLock { () -> Downstream? in
                let target = downstream
                downstream = nil
                return target
            }
            target?.receive(completion: completion)
        }
    }

    private func later(_ action: @escaping () -> Void) {
        scheduler.schedule(after: scheduler.now.advanced(by: interval), tolerance: tolerance, options: options, action)
    }

    func request(_ demand: Subscribers.Demand) {
        if case .subscribed(let subscription) = lock.withLock({ status }) {
            subscription.request(demand)
        }
    }

    func cancel() {
        let ended = lock.withLock { () -> (any Subscription)? in
            guard case .subscribed(let subscription) = status else { return nil }
            downstream = nil
            status = .terminal
            return subscription
        }
        ended?.cancel()
    }

    var description: String {
        "Delay"
    }

    var playgroundDescription: Any {
        description
    }
}
