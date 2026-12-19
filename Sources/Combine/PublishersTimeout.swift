// SPDX-License-Identifier: Apache-2.0

extension Publishers {
    /// A publisher that ends when its upstream lets a given length of time pass without an element.
    public struct Timeout<Upstream, Context>: Publisher where Upstream: Publisher, Context: Scheduler {
        public typealias Output = Upstream.Output

        public typealias Failure = Upstream.Failure

        public let upstream: Upstream

        public let interval: Context.SchedulerTimeType.Stride

        public let scheduler: Context

        public let options: Context.SchedulerOptions?

        public let customError: (() -> Publishers.Timeout<Upstream, Context>.Failure)?

        public init(upstream: Upstream, interval: Context.SchedulerTimeType.Stride, scheduler: Context, options: Context.SchedulerOptions?, customError: (() -> Publishers.Timeout<Upstream, Context>.Failure)?) {
            self.upstream = upstream
            self.interval = interval
            self.scheduler = scheduler
            self.options = options
            self.customError = customError
        }

        public func receive<S>(subscriber: S) where S: Subscriber, Upstream.Failure == S.Failure, Upstream.Output == S.Input {
            upstream.subscribe(TimeoutSubscriber(downstream: subscriber, interval: interval, scheduler: scheduler, options: options, customError: customError))
        }
    }
}

extension Publisher {
    /// Ends the stream when `interval` passes on `scheduler` without an element, normally or with
    /// the failure `customError` returns.
    public func timeout<S>(_ interval: S.SchedulerTimeType.Stride, scheduler: S, options: S.SchedulerOptions? = nil, customError: (() -> Self.Failure)? = nil) -> Publishers.Timeout<Self, S> where S: Scheduler {
        Publishers.Timeout(upstream: self, interval: interval, scheduler: scheduler, options: options, customError: customError)
    }
}

/// What `timeout(_:scheduler:options:customError:)` subscribes to its upstream; it is also the
/// subscription its downstream receives.
///
/// A repeating timer `interval` after `now`, with the scheduler's minimum tolerance and the given
/// options, is started when the subscription arrives and started anew on the first request and every
/// element. Any run of a timer action while the stream is live times out: the current timer is
/// cancelled, the closure is called, the upstream is cancelled, and the completion is delivered
/// in that action. Elements and the upstream's completion are delivered through the one-shot form
/// with the options; the upstream's completion first cancels the timer. A timer action that runs
/// before the downstream is handed its subscription stops the process, as in the simulator.
final class TimeoutSubscriber<Downstream, Context>: Subscriber, Subscription, CustomStringConvertible, CustomPlaygroundDisplayConvertible
where Downstream: Subscriber, Context: Scheduler {
    typealias Input = Downstream.Input
    typealias Failure = Downstream.Failure

    private let interval: Context.SchedulerTimeType.Stride
    private let scheduler: Context
    private let options: Context.SchedulerOptions?
    private let customError: (() -> Failure)?
    private let lock = CombineLock()
    private var status = SubscriptionStatus.awaitingSubscription
    private var downstream: Downstream?
    private var timer: (any Cancellable)?
    private var handedOver = false
    private var requested = false

    init(downstream: Downstream, interval: Context.SchedulerTimeType.Stride, scheduler: Context, options: Context.SchedulerOptions?, customError: (() -> Failure)?) {
        self.downstream = downstream
        self.interval = interval
        self.scheduler = scheduler
        self.options = options
        self.customError = customError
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
        restartTimer(cancellingFirst: false)
        lock.withLock { handedOver = true }
        target.receive(subscription: self)
    }

    private func startTimer() -> any Cancellable {
        scheduler.schedule(after: scheduler.now.advanced(by: interval), interval: interval, tolerance: scheduler.minimumTolerance, options: options) { [self] in
            timedOut()
        }
    }

    /// Replaces the running timer by a new one, cancelling the old one before or after starting
    /// the new one, as the simulator does for elements and for requests respectively.
    private func restartTimer(cancellingFirst: Bool) {
        if cancellingFirst {
            let old = lock.withLock { () -> (any Cancellable)?? in
                guard case .subscribed = status else { return nil }
                let old = timer
                timer = nil
                return .some(old)
            }
            guard let old else { return }
            old?.cancel()
            let fresh = startTimer()
            let stale = lock.withLock { () -> (any Cancellable)? in
                guard case .subscribed = status else { return fresh }
                let stale = timer
                timer = fresh
                return stale
            }
            stale?.cancel()
        } else {
            let fresh = startTimer()
            let old = lock.withLock { () -> (any Cancellable)? in
                guard case .subscribed = status else { return fresh }
                let old = timer
                timer = fresh
                return old
            }
            old?.cancel()
        }
    }

    private func timedOut() {
        let ended = lock.withLock { () -> (any Subscription, (any Cancellable)?, Downstream?)? in
            guard case .subscribed(let subscription) = status else { return nil }
            precondition(handedOver, "Timeout: the timer fired before the subscriber received its subscription")
            status = .terminal
            let current = timer
            timer = nil
            let target = downstream
            downstream = nil
            return (subscription, current, target)
        }
        guard let (subscription, current, target) = ended else { return }
        current?.cancel()
        let completion: Subscribers.Completion<Failure>
        if let customError {
            completion = .failure(customError())
        } else {
            completion = .finished
        }
        subscription.cancel()
        target?.receive(completion: completion)
    }

    func receive(_ input: Input) -> Subscribers.Demand {
        let active = lock.withLock { () -> Bool in
            guard case .subscribed = status else { return false }
            return true
        }
        guard active else { return .none }
        restartTimer(cancellingFirst: true)
        scheduler.schedule(options: options) { [self] in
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
        let current = lock.withLock { () -> (any Cancellable)?? in
            guard case .subscribed = status else { return nil }
            status = .terminal
            let current = timer
            timer = nil
            return .some(current)
        }
        guard let current else { return }
        current?.cancel()
        scheduler.schedule(options: options) { [self] in
            let target = lock.withLock { () -> Downstream? in
                let target = downstream
                downstream = nil
                return target
            }
            target?.receive(completion: completion)
        }
    }

    func request(_ demand: Subscribers.Demand) {
        let action = lock.withLock { () -> (any Subscription, Bool)? in
            guard case .subscribed(let subscription) = status else { return nil }
            let first = !requested
            requested = true
            return (subscription, first)
        }
        guard let (subscription, first) = action else { return }
        if first {
            restartTimer(cancellingFirst: false)
        }
        subscription.request(demand)
    }

    func cancel() {
        let ended = lock.withLock { () -> (any Subscription, (any Cancellable)?)? in
            downstream = nil
            guard case .subscribed(let subscription) = status else { return nil }
            status = .terminal
            let current = timer
            timer = nil
            return (subscription, current)
        }
        guard let (subscription, current) = ended else { return }
        current?.cancel()
        subscription.cancel()
    }

    var description: String {
        "Timeout"
    }

    var playgroundDescription: Any {
        description
    }
}
