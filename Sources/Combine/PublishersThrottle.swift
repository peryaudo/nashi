// SPDX-License-Identifier: Apache-2.0

extension Publishers {
    /// A publisher that publishes either the newest or the first element received in each interval.
    public struct Throttle<Upstream, Context>: Publisher where Upstream: Publisher, Context: Scheduler {
        public typealias Output = Upstream.Output

        public typealias Failure = Upstream.Failure

        public let upstream: Upstream

        public let interval: Context.SchedulerTimeType.Stride

        public let scheduler: Context

        public let latest: Bool

        public init(upstream: Upstream, interval: Context.SchedulerTimeType.Stride, scheduler: Context, latest: Bool) {
            self.upstream = upstream
            self.interval = interval
            self.scheduler = scheduler
            self.latest = latest
        }

        public func receive<S>(subscriber: S) where S: Subscriber, Upstream.Failure == S.Failure, Upstream.Output == S.Input {
            upstream.subscribe(ThrottleSubscriber(downstream: subscriber, interval: interval, scheduler: scheduler, latest: latest))
        }
    }
}

extension Publisher {
    /// Publishes the newest or the first element the upstream sent in each interval of `interval`.
    public func throttle<S>(for interval: S.SchedulerTimeType.Stride, scheduler: S, latest: Bool) -> Publishers.Throttle<Self, S> where S: Scheduler {
        Publishers.Throttle(upstream: self, interval: interval, scheduler: scheduler, latest: latest)
    }
}

/// What `throttle(for:scheduler:latest:)` subscribes to its upstream; it is also the subscription
/// its downstream receives.
///
/// The upstream is asked for an unlimited number of elements once the downstream has its
/// subscription. With `latest` true the newest element is retained until demand permits
/// delivery. With `latest` false, an unscheduled element is retained for its interval,
/// then replaced by the first arrival in a new interval. With demand, an emission is
/// scheduled immediately or at the end of the current interval. The emission
/// records `now` as the time of the last emission and delivers the held element. A completion that
/// arrives while an emission is scheduled follows that emission; otherwise it is scheduled by
/// itself. No scheduler options are passed.
final class ThrottleSubscriber<Downstream, Context>: Subscriber, Subscription, CustomStringConvertible, CustomPlaygroundDisplayConvertible
where Downstream: Subscriber, Context: Scheduler {
    typealias Input = Downstream.Input
    typealias Failure = Downstream.Failure
    typealias Time = Context.SchedulerTimeType

    private enum Plan {
        case now
        case after(Time)
    }

    private let interval: Time.Stride
    private let scheduler: Context
    private let latest: Bool
    private let lock = CombineLock()
    private var status = SubscriptionStatus.awaitingSubscription
    private var downstream: Downstream?
    private var demand = Subscribers.Demand.none
    private var held: Input?
    private var waitingDeadline: Time?
    private var emissionScheduled = false
    private var pendingCompletion: Subscribers.Completion<Failure>?
    private var lastEmission: Time?

    init(downstream: Downstream, interval: Time.Stride, scheduler: Context, latest: Bool) {
        self.downstream = downstream
        self.interval = interval
        self.scheduler = scheduler
        self.latest = latest
        // The simulator reads `now` here, on the subscription, and on every event (oracle run).
        _ = scheduler.now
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
        _ = scheduler.now
        target.receive(subscription: self)
        subscription.request(.unlimited)
    }

    func receive(_ input: Input) -> Subscribers.Demand {
        let active = lock.withLock { () -> Bool in
            guard case .subscribed = status else { return false }
            return true
        }
        guard active else { return .none }
        let now = scheduler.now
        let plan = lock.withLock { () -> Plan? in
            guard case .subscribed = status else { return nil }
            if let deadline = waitingDeadline, now >= deadline {
                held = nil
                waitingDeadline = nil
            }
            if held == nil || latest {
                held = input
                if !latest && demand == 0 && !emissionScheduled {
                    let previousDeadline = lastEmission?.advanced(by: interval)
                    waitingDeadline = previousDeadline.flatMap { now < $0 ? $0 : nil }
                        ?? now.advanced(by: interval)
                }
            }
            return claimEmission(at: now)
        }
        if let plan {
            scheduleEmission(plan)
        }
        return .none
    }

    func request(_ demand: Subscribers.Demand) {
        let waiting = lock.withLock { () -> Bool in
            self.demand += demand
            return held != nil && !emissionScheduled && downstream != nil
        }
        guard waiting else { return }
        let now = scheduler.now
        let plan = lock.withLock { () -> Plan? in
            if let deadline = waitingDeadline, now >= deadline {
                held = nil
                waitingDeadline = nil
                return nil
            }
            return claimEmission(at: now)
        }
        if let plan {
            scheduleEmission(plan)
        }
    }

    /// Marks an emission as scheduled and says when it is to run; called with the lock held.
    private func claimEmission(at now: Time) -> Plan? {
        guard held != nil, !emissionScheduled, demand > 0, downstream != nil else { return nil }
        emissionScheduled = true
        if let deadline = waitingDeadline {
            waitingDeadline = nil
            return .after(deadline)
        }
        guard let lastEmission else { return .now }
        let due = lastEmission.advanced(by: interval)
        return now < due ? .after(due) : .now
    }

    private func scheduleEmission(_ plan: Plan) {
        switch plan {
        case .now:
            scheduler.schedule(options: nil) { [self] in emit() }
        case .after(let date):
            scheduler.schedule(after: date, tolerance: scheduler.minimumTolerance, options: nil) { [self] in emit() }
        }
    }

    private func emit() {
        let completes = lock.withLock { () -> Bool? in
            guard emissionScheduled, held != nil, downstream != nil else { return nil }
            return pendingCompletion != nil
        }
        guard let completes else { return }
        let now: Time? = completes ? nil : scheduler.now
        let step = lock.withLock { () -> (Downstream, Input?, Subscribers.Completion<Failure>?)? in
            guard emissionScheduled, let target = downstream else { return nil }
            emissionScheduled = false
            if let now {
                lastEmission = now
            }
            var value: Input?
            if demand > 0, let element = held {
                demand -= 1
                held = nil
                value = element
            }
            let completion = pendingCompletion
            if completion != nil {
                pendingCompletion = nil
                downstream = nil
            }
            return (target, value, completion)
        }
        guard let (target, value, completion) = step else { return }
        if let value {
            let more = target.receive(value)
            if more > 0 {
                lock.withLock { demand += more }
            }
        }
        if let completion {
            target.receive(completion: completion)
        }
    }

    func receive(completion: Subscribers.Completion<Failure>) {
        let active = lock.withLock { () -> Bool in
            guard case .subscribed = status else { return false }
            return true
        }
        guard active else { return }
        _ = scheduler.now
        let alone = lock.withLock { () -> Bool? in
            guard case .subscribed = status else { return nil }
            status = .terminal
            if emissionScheduled {
                pendingCompletion = completion
                return false
            }
            return true
        }
        guard alone == true else { return }
        scheduler.schedule(options: nil) { [self] in
            let target = lock.withLock { () -> Downstream? in
                let target = downstream
                downstream = nil
                held = nil
                return target
            }
            target?.receive(completion: completion)
        }
    }

    func cancel() {
        let ended = lock.withLock { () -> (any Subscription)? in
            downstream = nil
            held = nil
            pendingCompletion = nil
            guard case .subscribed(let subscription) = status else { return nil }
            status = .terminal
            return subscription
        }
        ended?.cancel()
    }

    var description: String {
        "Throttle"
    }

    var playgroundDescription: Any {
        description
    }
}
