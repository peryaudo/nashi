// SPDX-License-Identifier: Apache-2.0

extension Publishers {
    /// A publisher that republishes the elements of its upstream until a second publisher produces an element.
    public struct PrefixUntilOutput<Upstream, Other>: Publisher where Upstream: Publisher, Other: Publisher {
        public typealias Output = Upstream.Output

        public typealias Failure = Upstream.Failure

        public let upstream: Upstream

        public let other: Other

        public init(upstream: Upstream, other: Other) {
            self.upstream = upstream
            self.other = other
        }

        public func receive<S>(subscriber: S) where S: Subscriber, Upstream.Failure == S.Failure, Upstream.Output == S.Input {
            let inner = PrefixUntilOutputSubscription<S>(downstream: subscriber)
            other.subscribe(PrefixUntilOutputTrigger<Other.Output, Other.Failure, S>(target: inner))
            upstream.subscribe(inner)
        }
    }
}

extension Publisher {
    /// Republishes the elements of the upstream until the given publisher produces an element.
    public func prefix<P>(untilOutputFrom publisher: P) -> Publishers.PrefixUntilOutput<Self, P> where P: Publisher {
        Publishers.PrefixUntilOutput(upstream: self, other: publisher)
    }
}

/// What `prefix(untilOutputFrom:)` subscribes to its second publisher; it carries the identifier of
/// the `PrefixUntilOutputSubscription` it reports to.
struct PrefixUntilOutputTrigger<Input, Failure, Downstream>: Subscriber
where Failure: Error, Downstream: Subscriber {
    let target: PrefixUntilOutputSubscription<Downstream>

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
        target.receiveTriggerCompletion()
    }
}

/// What `prefix(untilOutputFrom:)` subscribes to its upstream; it is also the subscription its
/// downstream receives, once the upstream handed one over.
///
/// The second publisher is asked for one element; the first element it sends after it handed over
/// a subscription cancels the upstream and finishes the downstream (also one that has not received
/// a subscription yet), and a completion of it is ignored. Until then the requests of the
/// downstream are passed on and the elements of the upstream are delivered as they come; a
/// completion of the upstream cancels the second publisher and is passed on if the upstream had
/// handed over a subscription. After the end or a `cancel()`, which cancels both subscriptions,
/// nothing is passed on and a subscription handed over is cancelled. `lock` guards every stored
/// variable.
final class PrefixUntilOutputSubscription<Downstream>: Subscriber, Subscription
where Downstream: Subscriber {
    typealias Input = Downstream.Input
    typealias Failure = Downstream.Failure

    private let downstream: Downstream
    private let lock = CombineLock()
    private var upstream: (any Subscription)?
    private var trigger: (any Subscription)?
    private var ended = false

    init(downstream: Downstream) {
        self.downstream = downstream
    }

    func receive(subscription: any Subscription) {
        let accepted = lock.withLock { () -> Bool in
            guard !ended, upstream == nil else { return false }
            upstream = subscription
            return true
        }
        guard accepted else {
            subscription.cancel()
            return
        }
        downstream.receive(subscription: self)
    }

    func receive(_ input: Input) -> Subscribers.Demand {
        let delivers = lock.withLock { !ended && upstream != nil }
        guard delivers else { return .none }
        return downstream.receive(input)
    }

    func receive(completion: Subscribers.Completion<Failure>) {
        let ending = lock.withLock { () -> (held: Bool, other: (any Subscription)?)? in
            guard !ended else { return nil }
            ended = true
            defer {
                upstream = nil
                trigger = nil
            }
            return (upstream != nil, trigger)
        }
        guard let ending else { return }
        ending.other?.cancel()
        if ending.held {
            downstream.receive(completion: completion)
        }
    }

    func request(_ demand: Subscribers.Demand) {
        let current = lock.withLock { ended ? nil : upstream }
        current?.request(demand)
    }

    func cancel() {
        let (current, other) = lock.withLock { () -> ((any Subscription)?, (any Subscription)?) in
            guard !ended else { return (nil, nil) }
            ended = true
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
            guard !ended, trigger == nil else { return false }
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
        let current = lock.withLock { () -> (any Subscription)?? in
            guard !ended, trigger != nil else { return nil }
            ended = true
            defer {
                upstream = nil
                trigger = nil
            }
            return .some(upstream)
        }
        guard let current else { return }
        current?.cancel()
        downstream.receive(completion: .finished)
    }

    fileprivate func receiveTriggerCompletion() {
        lock.withLock {
            if !ended {
                trigger = nil
            }
        }
    }
}
