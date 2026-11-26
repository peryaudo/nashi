// SPDX-License-Identifier: Apache-2.0

extension Subscribers {
    /// A subscriber that assigns each element to a property of an object.
    public final class Assign<Root, Input>: Subscriber, Cancellable, CustomStringConvertible, CustomReflectable, CustomPlaygroundDisplayConvertible {
        public typealias Failure = Never

        public private(set) var object: Root?

        public let keyPath: ReferenceWritableKeyPath<Root, Input>

        private var status = SubscriptionStatus.awaitingSubscription

        public init(object: Root, keyPath: ReferenceWritableKeyPath<Root, Input>) {
            self.object = object
            self.keyPath = keyPath
        }

        public func receive(subscription: any Subscription) {
            guard case .awaitingSubscription = status else {
                subscription.cancel()
                return
            }
            status = .subscribed(subscription)
            subscription.request(.unlimited)
        }

        public func receive(_ value: Input) -> Subscribers.Demand {
            guard case .subscribed = status, let object else { return .none }
            object[keyPath: keyPath] = value
            return .none
        }

        public func receive(completion: Subscribers.Completion<Never>) {
            guard case .subscribed = status else { return }
            status = .terminal
            object = nil
        }

        public func cancel() {
            guard case .subscribed(let subscription) = status else { return }
            status = .terminal
            object = nil
            subscription.cancel()
        }

        public var description: String {
            "Assign \(Root.self)."
        }

        public var customMirror: Mirror {
            Mirror(self, children: ["object": object as Any, "keyPath": keyPath, "status": status])
        }

        public var playgroundDescription: Any {
            description
        }
    }
}

extension Publisher where Failure == Never {
    /// Assigns each element to a property of an object and returns the cancellable.
    public func assign<Root>(to keyPath: ReferenceWritableKeyPath<Root, Output>, on object: Root) -> AnyCancellable {
        let assign = Subscribers.Assign(object: object, keyPath: keyPath)
        subscribe(assign)
        return AnyCancellable(assign)
    }
}
