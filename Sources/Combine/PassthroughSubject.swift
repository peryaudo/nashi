// SPDX-License-Identifier: Apache-2.0

/// A subject that hands each value it is sent to its subscribers and keeps none.
public final class PassthroughSubject<Output, Failure>: Subject where Failure: Error {
    private var conduits: [any SubjectConduit<Output, Failure>] = []
    private var upstreams: [any Subscription] = []
    /// Set by the first request of any subscriber; from then on every upstream is asked for all values.
    private var upstreamsRequested = false
    private var completion: Subscribers.Completion<Failure>?

    public init() {}

    deinit {
        for upstream in upstreams {
            upstream.cancel()
        }
    }

    public func send(subscription: any Subscription) {
        upstreams.append(subscription)
        if upstreamsRequested {
            subscription.request(.unlimited)
        }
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
        for conduit in conduits {
            conduit.offer(input)
        }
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

    private func downstreamRequested() {
        guard !upstreamsRequested else { return }
        upstreamsRequested = true
        for upstream in upstreams {
            upstream.request(.unlimited)
        }
    }

    private func remove(_ conduit: AnyObject) {
        conduits.removeAll { $0 === conduit }
    }

    /// The subscription of one subscriber: it delivers a value only while the subscriber's demand
    /// is positive, and lets go of the subject and the subscriber on cancel and on completion.
    private final class Inner<Downstream>: SubjectConduit, Subscription, CustomStringConvertible, CustomReflectable, CustomPlaygroundDisplayConvertible
    where Downstream: Subscriber, Downstream.Input == Output, Downstream.Failure == Failure {
        private var parent: PassthroughSubject?
        private var downstream: Downstream?
        private var demand = Subscribers.Demand.none

        init(parent: PassthroughSubject, downstream: Downstream) {
            self.parent = parent
            self.downstream = downstream
        }

        func offer(_ value: Output) {
            guard let downstream, demand > 0 else { return }
            demand -= 1
            demand += downstream.receive(value)
        }

        func finish(_ completion: Subscribers.Completion<Failure>) {
            guard let downstream else { return }
            self.downstream = nil
            parent = nil
            downstream.receive(completion: completion)
        }

        func request(_ demand: Subscribers.Demand) {
            guard let parent, downstream != nil else { return }
            self.demand += demand
            if demand > 0 {
                parent.downstreamRequested()
            }
        }

        func cancel() {
            guard let parent else { return }
            self.parent = nil
            downstream = nil
            parent.remove(self)
        }

        var description: String {
            "PassthroughSubject"
        }

        var customMirror: Mirror {
            Mirror(self, children: [
                ("parent", parent as Any),
                ("downstream", downstream as Any),
                ("demand", demand),
                ("subject", parent as Any),
            ])
        }

        var playgroundDescription: Any {
            description
        }
    }
}
