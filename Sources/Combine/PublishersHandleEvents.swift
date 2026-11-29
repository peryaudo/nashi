// SPDX-License-Identifier: Apache-2.0

extension Publishers {
    /// A publisher that runs the closures it was given when the events of a subscription occur.
    public struct HandleEvents<Upstream>: Publisher where Upstream: Publisher {
        public typealias Output = Upstream.Output
        public typealias Failure = Upstream.Failure

        public let upstream: Upstream

        public var receiveSubscription: ((any Subscription) -> Void)?

        public var receiveOutput: ((Publishers.HandleEvents<Upstream>.Output) -> Void)?

        public var receiveCompletion: ((Subscribers.Completion<Publishers.HandleEvents<Upstream>.Failure>) -> Void)?

        public var receiveCancel: (() -> Void)?

        public var receiveRequest: ((Subscribers.Demand) -> Void)?

        public init(
            upstream: Upstream,
            receiveSubscription: ((any Subscription) -> Void)? = nil,
            receiveOutput: ((Publishers.HandleEvents<Upstream>.Output) -> Void)? = nil,
            receiveCompletion: ((Subscribers.Completion<Publishers.HandleEvents<Upstream>.Failure>) -> Void)? = nil,
            receiveCancel: (() -> Void)? = nil,
            receiveRequest: ((Subscribers.Demand) -> Void)?
        ) {
            self.upstream = upstream
            self.receiveSubscription = receiveSubscription
            self.receiveOutput = receiveOutput
            self.receiveCompletion = receiveCompletion
            self.receiveCancel = receiveCancel
            self.receiveRequest = receiveRequest
        }

        public func receive<S>(subscriber: S)
        where S: Subscriber, Upstream.Failure == S.Failure, Upstream.Output == S.Input {
            let closures = HandleEventsClosures<Output, Failure>(
                receiveSubscription: receiveSubscription,
                receiveOutput: receiveOutput,
                receiveCompletion: receiveCompletion,
                receiveCancel: receiveCancel,
                receiveRequest: receiveRequest
            )
            upstream.subscribe(HandleEventsSubscriber(closures: closures, downstream: subscriber))
        }
    }
}

extension Publisher {
    /// Runs the given closures when the events of a subscription occur.
    public func handleEvents(
        receiveSubscription: ((any Subscription) -> Void)? = nil,
        receiveOutput: ((Self.Output) -> Void)? = nil,
        receiveCompletion: ((Subscribers.Completion<Self.Failure>) -> Void)? = nil,
        receiveCancel: (() -> Void)? = nil,
        receiveRequest: ((Subscribers.Demand) -> Void)? = nil
    ) -> Publishers.HandleEvents<Self> {
        Publishers.HandleEvents(
            upstream: self,
            receiveSubscription: receiveSubscription,
            receiveOutput: receiveOutput,
            receiveCompletion: receiveCompletion,
            receiveCancel: receiveCancel,
            receiveRequest: receiveRequest
        )
    }
}

/// The closures of one `HandleEvents` publisher, taken when a subscriber is attached.
struct HandleEventsClosures<Output, Failure: Error> {
    let receiveSubscription: ((any Subscription) -> Void)?
    let receiveOutput: ((Output) -> Void)?
    let receiveCompletion: ((Subscribers.Completion<Failure>) -> Void)?
    let receiveCancel: (() -> Void)?
    let receiveRequest: ((Subscribers.Demand) -> Void)?
}

/// What `HandleEvents` subscribes to its upstream; it is also the subscription its downstream
/// receives.
///
/// It runs each closure beside the event it belongs to and passes the event on. A cancel or a
/// completion ends it: the closures and the upstream's subscription are released, later requests
/// and cancels go nowhere, and later elements and completions are passed on without a closure.
final class HandleEventsSubscriber<Downstream>: Subscriber, Subscription, CustomStringConvertible, CustomReflectable, CustomPlaygroundDisplayConvertible
where Downstream: Subscriber {
    typealias Input = Downstream.Input
    typealias Failure = Downstream.Failure

    private enum Status {
        case awaitingSubscription
        case subscribed(any Subscription)
        case terminal
    }

    private let downstream: Downstream
    private let lock = CombineLock()
    private var status = Status.awaitingSubscription
    private var closures: HandleEventsClosures<Input, Failure>?

    init(closures: HandleEventsClosures<Input, Failure>, downstream: Downstream) {
        self.closures = closures
        self.downstream = downstream
    }

    func receive(subscription: any Subscription) {
        let (closure, accepted) = lock.withLock { () -> (((any Subscription) -> Void)?, Bool) in
            guard case .awaitingSubscription = status else { return (closures?.receiveSubscription, false) }
            status = .subscribed(subscription)
            return (closures?.receiveSubscription, true)
        }
        closure?(subscription)
        guard accepted else {
            subscription.cancel()
            return
        }
        downstream.receive(subscription: self)
    }

    func receive(_ input: Input) -> Subscribers.Demand {
        lock.withLock { closures?.receiveOutput }?(input)
        let demand = downstream.receive(input)
        if demand > .none {
            lock.withLock { closures?.receiveRequest }?(demand)
        }
        return demand
    }

    func receive(completion: Subscribers.Completion<Failure>) {
        let closure = lock.withLock { () -> ((Subscribers.Completion<Failure>) -> Void)? in
            let closure = closures?.receiveCompletion
            closures = nil
            status = .terminal
            return closure
        }
        closure?(completion)
        downstream.receive(completion: completion)
    }

    func request(_ demand: Subscribers.Demand) {
        let found = lock.withLock { () -> (any Subscription, ((Subscribers.Demand) -> Void)?)? in
            guard case .subscribed(let subscription) = status else { return nil }
            return (subscription, closures?.receiveRequest)
        }
        guard let (subscription, closure) = found else { return }
        closure?(demand)
        subscription.request(demand)
    }

    func cancel() {
        let found = lock.withLock { () -> (any Subscription, (() -> Void)?)? in
            guard case .subscribed(let subscription) = status else { return nil }
            let closure = closures?.receiveCancel
            closures = nil
            status = .terminal
            return (subscription, closure)
        }
        guard let (subscription, closure) = found else { return }
        closure?()
        subscription.cancel()
    }

    var description: String {
        "HandleEvents"
    }

    var customMirror: Mirror {
        Mirror(self, children: [:])
    }

    var playgroundDescription: Any {
        description
    }
}
