// SPDX-License-Identifier: Apache-2.0

extension Publishers {
    /// A publisher that drops the elements of its upstream until a second publisher produces an element.
    public struct DropUntilOutput<Upstream, Other>: Publisher where Upstream: Publisher, Other: Publisher, Upstream.Failure == Other.Failure {
        public typealias Output = Upstream.Output

        public typealias Failure = Upstream.Failure

        public let upstream: Upstream

        public let other: Other

        public init(upstream: Upstream, other: Other) {
            self.upstream = upstream
            self.other = other
        }

        public func receive<S>(subscriber: S) where S: Subscriber, Upstream.Failure == S.Failure, Upstream.Output == S.Input {
            let inner = DropUntilOutputSubscription<S>(downstream: subscriber)
            subscriber.receive(subscription: inner)
            other.subscribe(DropUntilOutputTrigger<Other.Output, S>(target: inner))
            upstream.subscribe(inner)
        }
    }
}

extension Publishers.DropUntilOutput: Equatable where Upstream: Equatable, Other: Equatable {
    public static func == (lhs: Publishers.DropUntilOutput<Upstream, Other>, rhs: Publishers.DropUntilOutput<Upstream, Other>) -> Bool {
        lhs.upstream == rhs.upstream && lhs.other == rhs.other
    }
}

extension Publisher {
    /// Drops the elements of the upstream until the given publisher produces an element.
    public func drop<P>(untilOutputFrom publisher: P) -> Publishers.DropUntilOutput<Self, P> where P: Publisher, Self.Failure == P.Failure {
        Publishers.DropUntilOutput(upstream: self, other: publisher)
    }
}

/// What `drop(untilOutputFrom:)` subscribes to its second publisher; it carries the identifier of
/// the `DropUntilOutputSubscription` it reports to.
struct DropUntilOutputTrigger<Input, Downstream>: Subscriber, CustomStringConvertible, CustomReflectable, CustomPlaygroundDisplayConvertible
where Downstream: Subscriber {
    typealias Failure = Downstream.Failure

    let target: DropUntilOutputSubscription<Downstream>

    var combineIdentifier: CombineIdentifier {
        CombineIdentifier(target)
    }

    func receive(subscription: any Subscription) {
        target.receiveTrigger(subscription: subscription)
    }

    func receive(_ input: Input) -> Subscribers.Demand {
        target.receiveTrigger()
        return .none
    }

    func receive(completion: Subscribers.Completion<Failure>) {
        target.receiveTrigger(completion: completion)
    }

    var description: String {
        "DropUntilOutput"
    }

    var customMirror: Mirror {
        Mirror(self, children: [:])
    }

    var playgroundDescription: Any {
        description
    }
}

/// What `drop(untilOutputFrom:)` subscribes to its upstream; it is also the subscription its
/// downstream receives, which it hands over before it subscribes to either publisher.
///
/// The requests of the downstream wait until the upstream hands over a subscription and are then
/// passed on. The second publisher is asked for one element; until it sends one (even before it
/// handed over a subscription), the elements of the upstream are dropped with no demand handed
/// back, and afterwards they are delivered as they come. A completion of the second publisher
/// before its element cancels the upstream and is passed on; one after it is ignored. A completion
/// of the upstream is passed on once, and the upstream's subscription is kept for later requests
/// and `cancel()`; a subscription the upstream hands over after it completed is cancelled. After a
/// `cancel()`, which cancels both subscriptions, nothing is passed on. `lock` guards every stored
/// variable.
final class DropUntilOutputSubscription<Downstream>: Subscriber, Subscription, CustomStringConvertible, CustomReflectable, CustomPlaygroundDisplayConvertible
where Downstream: Subscriber {
    typealias Input = Downstream.Input
    typealias Failure = Downstream.Failure

    private let downstream: Downstream
    private let lock = CombineLock()
    private var upstream: (any Subscription)?
    private var trigger: (any Subscription)?
    private var pending = Subscribers.Demand.none
    private var triggered = false
    private var completed = false
    private var cancelled = false

    init(downstream: Downstream) {
        self.downstream = downstream
    }

    func receive(subscription: any Subscription) {
        let demand = lock.withLock { () -> Subscribers.Demand? in
            guard !cancelled, !completed, upstream == nil else { return nil }
            upstream = subscription
            defer { pending = .none }
            return pending
        }
        guard let demand else {
            subscription.cancel()
            return
        }
        if demand > 0 {
            subscription.request(demand)
        }
    }

    func receive(_ input: Input) -> Subscribers.Demand {
        let delivers = lock.withLock { !cancelled && !completed && triggered }
        guard delivers else { return .none }
        return downstream.receive(input)
    }

    func receive(completion: Subscribers.Completion<Failure>) {
        let accepted = lock.withLock { () -> Bool in
            guard !cancelled, !completed else { return false }
            completed = true
            return true
        }
        if accepted {
            downstream.receive(completion: completion)
        }
    }

    func request(_ demand: Subscribers.Demand) {
        let current = lock.withLock { () -> (any Subscription)? in
            guard !cancelled else { return nil }
            guard let upstream else {
                pending += demand
                return nil
            }
            return upstream
        }
        current?.request(demand)
    }

    func cancel() {
        let (current, other) = lock.withLock { () -> ((any Subscription)?, (any Subscription)?) in
            guard !cancelled else { return (nil, nil) }
            cancelled = true
            defer {
                upstream = nil
                trigger = nil
            }
            return (upstream, trigger)
        }
        current?.cancel()
        other?.cancel()
    }

    fileprivate func receiveTrigger(subscription: any Subscription) {
        let accepted = lock.withLock { () -> Bool in
            guard !cancelled, trigger == nil else { return false }
            trigger = subscription
            return true
        }
        if accepted {
            subscription.request(.max(1))
        } else {
            subscription.cancel()
        }
    }

    fileprivate func receiveTrigger() {
        lock.withLock {
            triggered = true
            trigger = nil
        }
    }

    fileprivate func receiveTrigger(completion: Subscribers.Completion<Failure>) {
        let current = lock.withLock { () -> (any Subscription)?? in
            guard !cancelled, !completed, !triggered else { return nil }
            trigger = nil
            defer { upstream = nil }
            return .some(upstream)
        }
        guard let current else { return }
        current?.cancel()
        downstream.receive(completion: completion)
    }

    var description: String {
        "DropUntilOutput"
    }

    var customMirror: Mirror {
        Mirror(self, children: [:])
    }

    var playgroundDescription: Any {
        description
    }
}
