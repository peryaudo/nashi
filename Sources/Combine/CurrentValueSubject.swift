// SPDX-License-Identifier: Apache-2.0

/// A subject that keeps the latest value and publishes each new one.
public final class CurrentValueSubject<Output, Failure>: Subject where Failure: Error {
    private var currentValue: Output
    private var conduits: [any SubjectConduit<Output, Failure>] = []
    private var upstreams: [any Subscription] = []
    private var completion: Subscribers.Completion<Failure>?

    /// Setting the value publishes it, also when it equals the old one and after a completion.
    public var value: Output {
        get {
            currentValue
        }
        set {
            currentValue = newValue
            publish(newValue)
        }
    }

    public init(_ value: Output) {
        currentValue = value
    }

    deinit {
        for upstream in upstreams {
            upstream.cancel()
        }
    }

    public func send(subscription: any Subscription) {
        upstreams.append(subscription)
        subscription.request(.unlimited)
    }

    public func receive<S>(subscriber: S) where S: Subscriber, Failure == S.Failure, Output == S.Input {
        if let completion {
            subscriber.receive(subscription: Subscriptions.empty)
            subscriber.receive(completion: completion)
            return
        }
        let conduit = Inner(parent: self, downstream: subscriber)
        conduits.append(conduit)
        subscriber.receive(subscription: conduit)
    }

    public func send(_ input: Output) {
        guard completion == nil else { return }
        currentValue = input
        publish(input)
    }

    public func send(completion: Subscribers.Completion<Failure>) {
        guard self.completion == nil else { return }
        self.completion = completion
        let finished = conduits
        conduits = []
        for conduit in finished {
            conduit.finish(completion)
        }
    }

    private func publish(_ value: Output) {
        for conduit in conduits {
            conduit.offer(value)
        }
    }

    private func remove(_ conduit: AnyObject) {
        conduits.removeAll { $0 === conduit }
    }

    /// The subscription of one subscriber. A value that arrives while the demand is zero is not
    /// kept, but marks the subject's current value as owed: the next positive request delivers it.
    private final class Inner<Downstream>: SubjectConduit, Subscription, CustomStringConvertible, CustomReflectable, CustomPlaygroundDisplayConvertible
    where Downstream: Subscriber, Downstream.Input == Output, Downstream.Failure == Failure {
        private var parent: CurrentValueSubject?
        private var downstream: Downstream?
        private var demand = Subscribers.Demand.none
        private var deliveredCurrentValue = false

        init(parent: CurrentValueSubject, downstream: Downstream) {
            self.parent = parent
            self.downstream = downstream
        }

        func offer(_ value: Output) {
            guard let downstream else { return }
            guard demand > 0 else {
                deliveredCurrentValue = false
                return
            }
            deliver(value, to: downstream)
        }

        func finish(_ completion: Subscribers.Completion<Failure>) {
            guard let downstream else { return }
            self.downstream = nil
            parent = nil
            downstream.receive(completion: completion)
        }

        func request(_ demand: Subscribers.Demand) {
            guard let parent, let downstream else { return }
            self.demand += demand
            if !deliveredCurrentValue, self.demand > 0 {
                deliver(parent.currentValue, to: downstream)
            }
        }

        private func deliver(_ value: Output, to downstream: Downstream) {
            deliveredCurrentValue = true
            demand -= 1
            demand += downstream.receive(value)
        }

        func cancel() {
            guard let parent else { return }
            self.parent = nil
            downstream = nil
            parent.remove(self)
        }

        var description: String {
            "CurrentValueSubject"
        }

        var customMirror: Mirror {
            Mirror(reflecting: parent as Any)
        }

        var playgroundDescription: Any {
            description
        }
    }
}
