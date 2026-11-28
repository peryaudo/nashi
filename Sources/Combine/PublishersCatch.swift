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
            let core = CatchSubscription<Upstream.Failure, NewPublisher, S>(
                name: "Catch",
                downstream: subscriber,
                replace: { .success(handler($0)) },
                convert: { $0 })
            upstream.subscribe(CatchUpstreamSide(core: core))
        }
    }
}

extension Publisher {
    /// Replaces this publisher, when it fails, with the publisher `handler` makes from the failure.
    public func `catch`<P>(_ handler: @escaping (Self.Failure) -> P) -> Publishers.Catch<Self, P> where P: Publisher, Self.Output == P.Output {
        Publishers.Catch(upstream: self, handler: handler)
    }
}

/// What `catch` and `tryCatch` subscribe to their upstream; it reports to the one
/// `CatchSubscription` and carries its identifier.
struct CatchUpstreamSide<UpstreamFailure, NewPublisher, Downstream>: Subscriber, CustomStringConvertible, CustomReflectable, CustomPlaygroundDisplayConvertible
where UpstreamFailure: Error, NewPublisher: Publisher, Downstream: Subscriber, Downstream.Input == NewPublisher.Output {
    typealias Input = NewPublisher.Output
    typealias Failure = UpstreamFailure

    let core: CatchSubscription<UpstreamFailure, NewPublisher, Downstream>

    var combineIdentifier: CombineIdentifier {
        CombineIdentifier(core)
    }

    func receive(subscription: any Subscription) {
        core.receive(subscription: subscription, from: .upstream)
    }

    func receive(_ input: Input) -> Subscribers.Demand {
        core.receive(input, from: .upstream)
    }

    func receive(completion: Subscribers.Completion<UpstreamFailure>) {
        core.receiveUpstream(completion: completion)
    }

    var description: String {
        core.description
    }

    var customMirror: Mirror {
        core.customMirror
    }

    var playgroundDescription: Any {
        description
    }
}

/// What `catch` and `tryCatch` subscribe to the publisher that takes the upstream's place.
struct CatchReplacementSide<UpstreamFailure, NewPublisher, Downstream>: Subscriber, CustomStringConvertible, CustomReflectable, CustomPlaygroundDisplayConvertible
where UpstreamFailure: Error, NewPublisher: Publisher, Downstream: Subscriber, Downstream.Input == NewPublisher.Output {
    typealias Input = NewPublisher.Output
    typealias Failure = NewPublisher.Failure

    let core: CatchSubscription<UpstreamFailure, NewPublisher, Downstream>

    var combineIdentifier: CombineIdentifier {
        CombineIdentifier(core)
    }

    func receive(subscription: any Subscription) {
        core.receive(subscription: subscription, from: .replacement)
    }

    func receive(_ input: Input) -> Subscribers.Demand {
        core.receive(input, from: .replacement)
    }

    func receive(completion: Subscribers.Completion<NewPublisher.Failure>) {
        core.receiveReplacement(completion: completion)
    }

    var description: String {
        core.description
    }

    var customMirror: Mirror {
        core.customMirror
    }

    var playgroundDescription: Any {
        description
    }
}

/// The publisher whose subscription `CatchSubscription` currently takes.
enum CatchPhase {
    case upstream
    case replacement
}

/// The subscription the downstream of `catch` or `tryCatch` receives, once the upstream handed
/// one over.
///
/// Every element of either publisher is delivered, whatever the state, and its demand is handed
/// back. Requests are passed on to the current publisher's subscription and counted; when the
/// upstream fails, `replace` gives the replacement (or the failure to end with), which is
/// subscribed to and asked for the demand not yet met once it hands over a subscription. Only
/// the current publisher's first subscription and its completion are taken; other subscriptions
/// are cancelled. `cancel()` acts only while a subscription is held. It stops the process, as the
/// simulator does, at a request for no elements while a subscription is held, at an element of the
/// upstream before its subscription or beyond the demand before it failed, and at a failure of
/// the upstream after `replace` gave a replacement. `lock` guards every stored variable.
final class CatchSubscription<UpstreamFailure, NewPublisher, Downstream>: Subscription, CustomStringConvertible, CustomReflectable, CustomPlaygroundDisplayConvertible
where UpstreamFailure: Error, NewPublisher: Publisher, Downstream: Subscriber, Downstream.Input == NewPublisher.Output {
    private enum Status {
        case awaitingSubscription
        case subscribed(any Subscription)
        case terminal
    }

    private let name: String
    private let downstream: Downstream
    private let replace: (UpstreamFailure) -> Result<NewPublisher, Downstream.Failure>
    private let convert: (NewPublisher.Failure) -> Downstream.Failure
    private let lock = CombineLock()
    private var phase = CatchPhase.upstream
    private var status = Status.awaitingSubscription
    private var demand = Subscribers.Demand.none
    private var replaced = false

    init(name: String,
         downstream: Downstream,
         replace: @escaping (UpstreamFailure) -> Result<NewPublisher, Downstream.Failure>,
         convert: @escaping (NewPublisher.Failure) -> Downstream.Failure) {
        self.name = name
        self.downstream = downstream
        self.replace = replace
        self.convert = convert
    }

    fileprivate func receive(subscription: any Subscription, from side: CatchPhase) {
        let accepted = lock.withLock { () -> Subscribers.Demand? in
            guard side == phase, case .awaitingSubscription = status else { return nil }
            status = .subscribed(subscription)
            return demand
        }
        guard let pending = accepted else {
            subscription.cancel()
            return
        }
        switch side {
        case .upstream:
            downstream.receive(subscription: self)
        case .replacement:
            if pending > 0 {
                subscription.request(pending)
            }
        }
    }

    fileprivate func receive(_ input: NewPublisher.Output, from side: CatchPhase) -> Subscribers.Demand {
        lock.withLock {
            if side == .upstream, phase == .upstream {
                switch status {
                case .awaitingSubscription:
                    preconditionFailure("\(name) received an element before a subscription")
                case .subscribed:
                    precondition(demand > 0, "\(name) received an element without demand")
                case .terminal:
                    break
                }
            }
            if demand > 0 {
                demand -= 1
            }
        }
        let more = downstream.receive(input)
        lock.withLock { demand += more }
        return more
    }

    fileprivate func receiveUpstream(completion: Subscribers.Completion<UpstreamFailure>) {
        let accepted = lock.withLock { () -> Bool in
            if case .failure = completion {
                precondition(!replaced, "\(name) received a failure after its replacement took over")
            }
            guard phase == .upstream, case .subscribed = status else { return false }
            if case .failure = completion {
                phase = .replacement
                status = .awaitingSubscription
            } else {
                status = .terminal
            }
            return true
        }
        guard accepted else { return }
        switch completion {
        case .finished:
            downstream.receive(completion: .finished)
        case .failure(let failure):
            switch replace(failure) {
            case .success(let replacement):
                lock.withLock { replaced = true }
                replacement.subscribe(CatchReplacementSide(core: self))
            case .failure(let thrown):
                lock.withLock { status = .terminal }
                downstream.receive(completion: .failure(thrown))
            }
        }
    }

    fileprivate func receiveReplacement(completion: Subscribers.Completion<NewPublisher.Failure>) {
        let accepted = lock.withLock { () -> Bool in
            guard phase == .replacement, case .subscribed = status else { return false }
            status = .terminal
            return true
        }
        guard accepted else { return }
        switch completion {
        case .finished:
            downstream.receive(completion: .finished)
        case .failure(let failure):
            downstream.receive(completion: .failure(convert(failure)))
        }
    }

    func request(_ demand: Subscribers.Demand) {
        let current = lock.withLock { () -> (any Subscription)? in
            switch status {
            case .terminal:
                return nil
            case .awaitingSubscription:
                self.demand += demand
                return nil
            case .subscribed(let subscription):
                precondition(demand != .none, "\(name) was requested no elements")
                self.demand += demand
                return subscription
            }
        }
        current?.request(demand)
    }

    func cancel() {
        let current = lock.withLock { () -> (any Subscription)? in
            guard case .subscribed(let subscription) = status else { return nil }
            status = .terminal
            return subscription
        }
        current?.cancel()
    }

    var description: String {
        name
    }

    var customMirror: Mirror {
        let pending = lock.withLock { demand }
        return Mirror(self, children: ["downstream": downstream, "demand": pending])
    }

    var playgroundDescription: Any {
        description
    }
}
