// SPDX-License-Identifier: Apache-2.0

extension Publishers {
    /// A publisher that subscribes to its upstream, and sends requests and cancellation to it, on a scheduler.
    public struct SubscribeOn<Upstream, Context>: Publisher where Upstream: Publisher, Context: Scheduler {
        public typealias Output = Upstream.Output

        public typealias Failure = Upstream.Failure

        public let upstream: Upstream

        public let scheduler: Context

        public let options: Context.SchedulerOptions?

        public init(upstream: Upstream, scheduler: Context, options: Context.SchedulerOptions?) {
            self.upstream = upstream
            self.scheduler = scheduler
            self.options = options
        }

        public func receive<S>(subscriber: S) where S: Subscriber, Upstream.Failure == S.Failure, Upstream.Output == S.Input {
            let inner = SubscribeOnSubscriber(downstream: subscriber, scheduler: scheduler, options: options)
            let upstream = self.upstream
            scheduler.schedule(options: options) {
                upstream.subscribe(inner)
            }
        }
    }
}

extension Publisher {
    /// Subscribes to the publisher, and requests from and cancels it, by means of a scheduler.
    public func subscribe<S>(on scheduler: S, options: S.SchedulerOptions? = nil) -> Publishers.SubscribeOn<Self, S> where S: Scheduler {
        Publishers.SubscribeOn(upstream: self, scheduler: scheduler, options: options)
    }
}

/// What `subscribe(on:options:)` subscribes to its upstream; it is also the subscription its
/// downstream receives.
///
/// Elements, the completion, and the demand the downstream returns pass straight through. Each
/// request and the first cancel become an action on the scheduler that reaches the upstream's
/// subscription when it runs, whatever happened in between. After a cancel nothing more reaches
/// the downstream.
final class SubscribeOnSubscriber<Downstream, Context>: Subscriber, Subscription, CustomStringConvertible, CustomPlaygroundDisplayConvertible
where Downstream: Subscriber, Context: Scheduler {
    typealias Input = Downstream.Input
    typealias Failure = Downstream.Failure

    private enum Status {
        case awaitingSubscription
        case subscribed(any Subscription)
        case terminal
    }

    private let scheduler: Context
    private let options: Context.SchedulerOptions?
    private let lock = CombineLock()
    private var status = Status.awaitingSubscription
    /// The downstream until it cancels or has received the completion.
    private var downstream: Downstream?

    init(downstream: Downstream, scheduler: Context, options: Context.SchedulerOptions?) {
        self.downstream = downstream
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
        let target = lock.withLock { () -> Downstream? in
            guard case .subscribed = status else { return nil }
            return downstream
        }
        guard let target else { return .none }
        return target.receive(input)
    }

    func receive(completion: Subscribers.Completion<Failure>) {
        let target = lock.withLock { () -> Downstream? in
            guard case .subscribed = status else { return nil }
            let target = downstream
            downstream = nil
            status = .terminal
            return target
        }
        target?.receive(completion: completion)
    }

    func request(_ demand: Subscribers.Demand) {
        let current = lock.withLock { status }
        guard case .subscribed(let subscription) = current else { return }
        scheduler.schedule(options: options) {
            subscription.request(demand)
        }
    }

    func cancel() {
        let ended = lock.withLock { () -> (any Subscription)? in
            guard case .subscribed(let subscription) = status else { return nil }
            status = .terminal
            downstream = nil
            return subscription
        }
        guard let ended else { return }
        scheduler.schedule(options: options) {
            ended.cancel()
        }
    }

    var description: String {
        "SubscribeOn"
    }

    var playgroundDescription: Any {
        description
    }
}
