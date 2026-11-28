// SPDX-License-Identifier: Apache-2.0

extension Publishers {
    /// A publisher that delivers what its upstream sends to the downstream subscriber on a scheduler.
    public struct ReceiveOn<Upstream, Context>: Publisher where Upstream: Publisher, Context: Scheduler {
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
            upstream.subscribe(ReceiveOnSubscriber(downstream: subscriber, scheduler: scheduler, options: options))
        }
    }
}

extension Publisher {
    /// Delivers elements and the completion to the downstream by means of a scheduler.
    public func receive<S>(on scheduler: S, options: S.SchedulerOptions? = nil) -> Publishers.ReceiveOn<Self, S> where S: Scheduler {
        Publishers.ReceiveOn(upstream: self, scheduler: scheduler, options: options)
    }
}

/// What `receive(on:options:)` subscribes to its upstream; it is also the subscription its
/// downstream receives.
///
/// The subscription is handed on, and requests and cancels are passed upstream, at once. Each
/// element and the completion becomes an action of its own on the scheduler, and the upstream is
/// given back no demand for an element; what the downstream returns when the action runs is
/// requested from the upstream then. An element's action delivers while the downstream has
/// neither cancelled nor received the completion. Once the upstream has completed, a cancel no
/// longer reaches anything, and the completion's action still delivers.
final class ReceiveOnSubscriber<Downstream, Context>: Subscriber, Subscription, CustomStringConvertible, CustomPlaygroundDisplayConvertible
where Downstream: Subscriber, Context: Scheduler {
    typealias Input = Downstream.Input
    typealias Failure = Downstream.Failure

    private enum Status {
        case awaitingSubscription
        case subscribed(any Subscription)
        case upstreamCompleted
        case cancelled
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
        let accepted = lock.withLock { () -> Bool in
            guard case .subscribed = status else { return false }
            return true
        }
        guard accepted else { return .none }
        scheduler.schedule(options: options) { [self] in
            deliver(input)
        }
        return .none
    }

    func receive(completion: Subscribers.Completion<Failure>) {
        let accepted = lock.withLock { () -> Bool in
            guard case .subscribed = status else { return false }
            status = .upstreamCompleted
            return true
        }
        guard accepted else { return }
        scheduler.schedule(options: options) { [self] in
            let target = lock.withLock { () -> Downstream? in
                let target = downstream
                downstream = nil
                return target
            }
            target?.receive(completion: completion)
        }
    }

    private func deliver(_ input: Input) {
        guard let target = lock.withLock({ downstream }) else { return }
        let demand = target.receive(input)
        guard demand > .none else { return }
        let current = lock.withLock { status }
        if case .subscribed(let subscription) = current {
            subscription.request(demand)
        }
    }

    func request(_ demand: Subscribers.Demand) {
        let current = lock.withLock { status }
        if case .subscribed(let subscription) = current {
            subscription.request(demand)
        }
    }

    func cancel() {
        let ended = lock.withLock { () -> (any Subscription)? in
            guard case .subscribed(let subscription) = status else { return nil }
            status = .cancelled
            downstream = nil
            return subscription
        }
        ended?.cancel()
    }

    var description: String {
        "ReceiveOn"
    }

    var playgroundDescription: Any {
        description
    }
}
