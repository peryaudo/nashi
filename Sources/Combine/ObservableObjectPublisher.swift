// SPDX-License-Identifier: Apache-2.0

/// The publisher of the changes of an observable object.
///
/// A subscriber receives every `send()` once it has requested any positive demand; the size of
/// the demand does not limit what it receives.
public final class ObservableObjectPublisher: Publisher {
    public typealias Output = Void
    public typealias Failure = Never

    private var conduits: [Inner] = []

    public init() {}

    public func receive<S>(subscriber: S) where S: Subscriber, S.Failure == Never, S.Input == Void {
        let conduit = Inner(parent: self, downstream: AnySubscriber(subscriber))
        conduits.append(conduit)
        subscriber.receive(subscription: conduit)
    }

    public func send() {
        for conduit in conduits {
            conduit.offer()
        }
    }

    private func remove(_ conduit: Inner) {
        conduits.removeAll { $0 === conduit }
    }

    /// The subscription of one subscriber. It refers to the publisher weakly, and keeps the
    /// subscriber after `cancel()` for as long as the subscription itself is referred to.
    private final class Inner: Subscription, CustomStringConvertible, CustomReflectable, CustomPlaygroundDisplayConvertible {
        private weak var parent: ObservableObjectPublisher?
        private let downstream: AnySubscriber<Void, Never>
        private var requested = false
        private var cancelled = false

        init(parent: ObservableObjectPublisher, downstream: AnySubscriber<Void, Never>) {
            self.parent = parent
            self.downstream = downstream
        }

        func offer() {
            guard requested, !cancelled else { return }
            _ = downstream.receive(())
        }

        func request(_ demand: Subscribers.Demand) {
            guard !cancelled, demand > 0 else { return }
            requested = true
        }

        func cancel() {
            guard !cancelled else { return }
            cancelled = true
            parent?.remove(self)
        }

        var description: String {
            "ObservableObjectPublisher"
        }

        var customMirror: Mirror {
            Mirror(self, children: [("downstream", downstream)])
        }

        var playgroundDescription: Any {
            description
        }
    }
}
