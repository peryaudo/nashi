// SPDX-License-Identifier: Apache-2.0

extension Publishers {
    /// A publisher that publishes an element only after a given time has passed without a newer one.
    public struct Debounce<Upstream, Context>: Publisher where Upstream: Publisher, Context: Scheduler {
        public typealias Output = Upstream.Output

        public typealias Failure = Upstream.Failure

        public let upstream: Upstream

        public let dueTime: Context.SchedulerTimeType.Stride

        public let scheduler: Context

        public let options: Context.SchedulerOptions?

        public init(upstream: Upstream, dueTime: Context.SchedulerTimeType.Stride, scheduler: Context, options: Context.SchedulerOptions?) {
            self.upstream = upstream
            self.dueTime = dueTime
            self.scheduler = scheduler
            self.options = options
        }

        public func receive<S>(subscriber: S) where S: Subscriber, Upstream.Failure == S.Failure, Upstream.Output == S.Input {
            upstream.subscribe(DebounceSubscriber(downstream: subscriber, dueTime: dueTime, scheduler: scheduler, options: options))
        }
    }
}

extension Publisher {
    /// Publishes an element only once `dueTime` has passed on `scheduler` without a newer element.
    public func debounce<S>(for dueTime: S.SchedulerTimeType.Stride, scheduler: S, options: S.SchedulerOptions? = nil) -> Publishers.Debounce<Self, S> where S: Scheduler {
        Publishers.Debounce(upstream: self, dueTime: dueTime, scheduler: scheduler, options: options)
    }
}

/// What `debounce(for:scheduler:options:)` subscribes to its upstream; it is also the subscription
/// its downstream receives.
///
/// The upstream is asked for an unlimited number of elements once the downstream has its
/// subscription; the downstream's requests are only counted. Each element schedules a repeating
/// action one due time after `now`, with the scheduler's minimum tolerance, and then cancels the
/// action of the element it replaces. An action delivers only while its element is the newest one
/// still waiting: it cancels itself and delivers if the downstream has demand left, and drops the
/// element otherwise. A completion drops the waiting element and is delivered through the
/// scheduler's one-shot form without options.
final class DebounceSubscriber<Downstream, Context>: Subscriber, Subscription, CustomStringConvertible, CustomPlaygroundDisplayConvertible
where Downstream: Subscriber, Context: Scheduler {
    typealias Input = Downstream.Input
    typealias Failure = Downstream.Failure

    private struct Waiting {
        let id: Int
        let value: Input
        let ticket: any Cancellable
    }

    private let dueTime: Context.SchedulerTimeType.Stride
    private let scheduler: Context
    private let options: Context.SchedulerOptions?
    private let lock = CombineLock()
    private var status = SubscriptionStatus.awaitingSubscription
    private var downstream: Downstream?
    private var demand = Subscribers.Demand.none
    private var waiting: Waiting?
    private var nextID = 0

    init(downstream: Downstream, dueTime: Context.SchedulerTimeType.Stride, scheduler: Context, options: Context.SchedulerOptions?) {
        self.downstream = downstream
        self.dueTime = dueTime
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
        subscription.request(.unlimited)
    }

    func receive(_ input: Input) -> Subscribers.Demand {
        let id = lock.withLock { () -> Int? in
            guard case .subscribed = status else { return nil }
            nextID += 1
            return nextID
        }
        guard let id else { return .none }
        let date = scheduler.now.advanced(by: dueTime)
        let ticket = scheduler.schedule(after: date, interval: dueTime, tolerance: scheduler.minimumTolerance, options: options) { [self] in
            fire(id)
        }
        let replaced = lock.withLock { () -> Waiting? in
            guard case .subscribed = status else { return nil }
            let replaced = waiting
            waiting = Waiting(id: id, value: input, ticket: ticket)
            return replaced
        }
        replaced?.ticket.cancel()
        return .none
    }

    private func fire(_ id: Int) {
        let taken = lock.withLock { () -> Waiting? in
            guard let current = waiting, current.id == id else { return nil }
            waiting = nil
            return current
        }
        guard let taken else { return }
        taken.ticket.cancel()
        let target = lock.withLock { () -> Downstream? in
            guard demand > 0, let downstream else { return nil }
            demand -= 1
            return downstream
        }
        guard let target else { return }
        let more = target.receive(taken.value)
        guard more > 0 else { return }
        lock.withLock { demand += more }
    }

    func receive(completion: Subscribers.Completion<Failure>) {
        let dropped = lock.withLock { () -> Waiting?? in
            guard case .subscribed = status else { return nil }
            status = .terminal
            let dropped = waiting
            waiting = nil
            return .some(dropped)
        }
        guard let dropped else { return }
        dropped?.ticket.cancel()
        scheduler.schedule(options: nil) { [self] in
            let target = lock.withLock { () -> Downstream? in
                let target = downstream
                downstream = nil
                return target
            }
            target?.receive(completion: completion)
        }
    }

    func request(_ demand: Subscribers.Demand) {
        lock.withLock { self.demand += demand }
    }

    func cancel() {
        let ended = lock.withLock { () -> (any Subscription, Waiting?)? in
            downstream = nil
            guard case .subscribed(let subscription) = status else { return nil }
            status = .terminal
            let dropped = waiting
            waiting = nil
            return (subscription, dropped)
        }
        guard let (subscription, dropped) = ended else { return }
        dropped?.ticket.cancel()
        subscription.cancel()
    }

    var description: String {
        "Debounce"
    }

    var playgroundDescription: Any {
        description
    }
}
