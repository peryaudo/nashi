// SPDX-License-Identifier: Apache-2.0

extension Publishers {
    /// A publisher that, when its upstream fails, continues with a publisher made from the failure.
    public struct Catch<Upstream, NewPublisher>: Publisher where Upstream: Publisher, NewPublisher: Publisher, Upstream.Output == NewPublisher.Output {
        public typealias Output = Upstream.Output

        public typealias Failure = NewPublisher.Failure

        public let upstream: Upstream

        public let handler: (Upstream.Failure) -> NewPublisher

        public init(upstream: Upstream, handler: @escaping (Upstream.Failure) -> NewPublisher) {
            self.upstream = upstream
            self.handler = handler
        }

        public func receive<S>(subscriber: S) where S: Subscriber, Upstream.Output == S.Input, NewPublisher.Failure == S.Failure {
            let handler = self.handler
            let inner = CatchSubscription<Upstream, NewPublisher, S>(name: "Catch", downstream: subscriber, handler: { .success(handler($0)) }, replacementFailure: { $0 })
            upstream.subscribe(CatchUpstreamSide(inner: inner))
        }
    }
}

extension Publisher {
    /// Replaces this publisher, when it fails, with the publisher `handler` makes from the failure.
    public func `catch`<P>(_ handler: @escaping (Self.Failure) -> P) -> Publishers.Catch<Self, P> where P: Publisher, Self.Output == P.Output {
        Publishers.Catch(upstream: self, handler: handler)
    }
}

/// The state `catch` and `tryCatch` keep for one subscriber; it is the subscription the subscriber
/// receives, and the two sides it subscribes to the upstream and to the replacement share its
/// identifier.
///
/// What it does is the behavior recorded in `docs/spec/Combine/ErrorHandling.md`: requests and
/// `cancel()` reach the publisher that is current; the replacement is asked for the demand still
/// outstanding when it hands over its subscription; elements are delivered in every state, and a
/// completion only from the publisher that is current. `handler` gives the replacement, or the
/// error a `tryCatch` closure threw.
final class CatchSubscription<Upstream, NewPublisher, Downstream>: Subscription, CustomStringConvertible, CustomReflectable, CustomPlaygroundDisplayConvertible
where Upstream: Publisher, NewPublisher: Publisher, Downstream: Subscriber, Upstream.Output == NewPublisher.Output, Downstream.Input == Upstream.Output {
    private enum Stage {
        case awaitingUpstream
        case upstream(any Subscription)
        case awaitingReplacement
        case replacement(any Subscription)
        case ended
        case cancelled
    }

    private let name: String
    private let downstream: Downstream
    private let handler: (Upstream.Failure) -> Result<NewPublisher, Downstream.Failure>
    private let replacementFailure: (NewPublisher.Failure) -> Downstream.Failure
    private let lock = CombineLock()
    private var stage = Stage.awaitingUpstream
    private var demand = Subscribers.Demand.none
    private var upstreamFailed = false
    private var replaced = false
    private var cancelled = false

    init(name: String, downstream: Downstream, handler: @escaping (Upstream.Failure) -> Result<NewPublisher, Downstream.Failure>, replacementFailure: @escaping (NewPublisher.Failure) -> Downstream.Failure) {
        self.name = name
        self.downstream = downstream
        self.handler = handler
        self.replacementFailure = replacementFailure
    }

    // MARK: The upstream

    func upstreamReceive(subscription: any Subscription) {
        let accepted = lock.withLock { () -> Bool in
            guard case .awaitingUpstream = stage else { return false }
            stage = .upstream(subscription)
            return true
        }
        guard accepted else {
            subscription.cancel()
            return
        }
        downstream.receive(subscription: self)
    }

    func upstreamReceive(_ input: Upstream.Output) -> Subscribers.Demand {
        let unrequested = lock.withLock { !upstreamFailed && !cancelled && demand == .none }
        precondition(!unrequested, "\(name): the upstream sent an element the subscriber has not requested")
        return deliver(input)
    }

    func upstreamReceive(completion: Subscribers.Completion<Upstream.Failure>) {
        switch completion {
        case .finished:
            let passes = lock.withLock { () -> Bool in
                guard case .upstream = stage else { return false }
                stage = .ended
                return true
            }
            if passes {
                downstream.receive(completion: .finished)
            }
        case .failure(let error):
            let recovers = lock.withLock { () -> Bool in
                precondition(!replaced, "\(name): the upstream failed again after it was replaced")
                guard case .upstream = stage else { return false }
                stage = .awaitingReplacement
                upstreamFailed = true
                return true
            }
            guard recovers else { return }
            switch handler(error) {
            case .success(let replacement):
                lock.withLock { replaced = true }
                replacement.subscribe(CatchReplacementSide(inner: self))
            case .failure(let thrown):
                lock.withLock { stage = .ended }
                downstream.receive(completion: .failure(thrown))
            }
        }
    }

    // MARK: The replacement

    func replacementReceive(subscription: any Subscription) {
        let outstanding = lock.withLock { () -> Subscribers.Demand? in
            guard case .awaitingReplacement = stage else { return nil }
            stage = .replacement(subscription)
            return demand
        }
        guard let outstanding else {
            subscription.cancel()
            return
        }
        if outstanding > 0 {
            subscription.request(outstanding)
        }
    }

    func replacementReceive(_ input: NewPublisher.Output) -> Subscribers.Demand {
        deliver(input)
    }

    func replacementReceive(completion: Subscribers.Completion<NewPublisher.Failure>) {
        let passes = lock.withLock { () -> Bool in
            guard case .replacement = stage else { return false }
            stage = .ended
            return true
        }
        guard passes else { return }
        switch completion {
        case .finished:
            downstream.receive(completion: .finished)
        case .failure(let error):
            downstream.receive(completion: .failure(replacementFailure(error)))
        }
    }

    private func deliver(_ input: Upstream.Output) -> Subscribers.Demand {
        lock.withLock {
            if demand > 0 && demand != .unlimited { demand -= 1 }
        }
        let more = downstream.receive(input)
        lock.withLock { demand += more }
        return more
    }

    // MARK: The downstream

    func request(_ demand: Subscribers.Demand) {
        precondition(demand > 0, "\(name): a subscription request must be for at least one value")
        let current = lock.withLock { () -> (any Subscription)? in
            self.demand += demand
            switch stage {
            case .upstream(let subscription), .replacement(let subscription):
                return subscription
            default:
                return nil
            }
        }
        current?.request(demand)
    }

    func cancel() {
        let current = lock.withLock { () -> (any Subscription)? in
            switch stage {
            case .upstream(let subscription), .replacement(let subscription):
                stage = .cancelled
                cancelled = true
                return subscription
            default:
                return nil
            }
        }
        current?.cancel()
    }

    var description: String {
        name
    }

    var customMirror: Mirror {
        let outstanding = lock.withLock { demand }
        return Mirror(self, children: [("downstream", downstream as Any), ("demand", outstanding as Any)])
    }

    var playgroundDescription: Any {
        description
    }
}

/// What `catch` and `tryCatch` subscribe to their upstream.
struct CatchUpstreamSide<Upstream, NewPublisher, Downstream>: Subscriber, CustomStringConvertible, CustomReflectable, CustomPlaygroundDisplayConvertible
where Upstream: Publisher, NewPublisher: Publisher, Downstream: Subscriber, Upstream.Output == NewPublisher.Output, Downstream.Input == Upstream.Output {
    typealias Input = Upstream.Output
    typealias Failure = Upstream.Failure

    let inner: CatchSubscription<Upstream, NewPublisher, Downstream>

    var combineIdentifier: CombineIdentifier {
        inner.combineIdentifier
    }

    func receive(subscription: any Subscription) {
        inner.upstreamReceive(subscription: subscription)
    }

    func receive(_ input: Input) -> Subscribers.Demand {
        inner.upstreamReceive(input)
    }

    func receive(completion: Subscribers.Completion<Failure>) {
        inner.upstreamReceive(completion: completion)
    }

    var description: String {
        inner.description
    }

    var customMirror: Mirror {
        inner.customMirror
    }

    var playgroundDescription: Any {
        inner.playgroundDescription
    }
}

/// What `catch` and `tryCatch` subscribe to the publisher their closure returned.
struct CatchReplacementSide<Upstream, NewPublisher, Downstream>: Subscriber, CustomStringConvertible, CustomReflectable, CustomPlaygroundDisplayConvertible
where Upstream: Publisher, NewPublisher: Publisher, Downstream: Subscriber, Upstream.Output == NewPublisher.Output, Downstream.Input == Upstream.Output {
    typealias Input = NewPublisher.Output
    typealias Failure = NewPublisher.Failure

    let inner: CatchSubscription<Upstream, NewPublisher, Downstream>

    var combineIdentifier: CombineIdentifier {
        inner.combineIdentifier
    }

    func receive(subscription: any Subscription) {
        inner.replacementReceive(subscription: subscription)
    }

    func receive(_ input: Input) -> Subscribers.Demand {
        inner.replacementReceive(input)
    }

    func receive(completion: Subscribers.Completion<Failure>) {
        inner.replacementReceive(completion: completion)
    }

    var description: String {
        inner.description
    }

    var customMirror: Mirror {
        inner.customMirror
    }

    var playgroundDescription: Any {
        inner.playgroundDescription
    }
}
