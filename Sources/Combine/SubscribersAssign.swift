// SPDX-License-Identifier: Apache-2.0

import NashiRuntime

extension Subscribers {
    /// A subscriber that assigns each element to a property of an object.
    public final class Assign<Root, Input>: Subscriber, Cancellable, CustomStringConvertible, CustomReflectable, CustomPlaygroundDisplayConvertible {
        public typealias Failure = Never

        public var object: Root? {
            nashiUnimplemented("Subscribers.Assign.object")
        }

        public var keyPath: ReferenceWritableKeyPath<Root, Input> {
            nashiUnimplemented("Subscribers.Assign.keyPath")
        }

        public init(object: Root, keyPath: ReferenceWritableKeyPath<Root, Input>) {
            nashiUnimplemented("Subscribers.Assign.init(object:keyPath:)")
        }

        public func receive(subscription: any Subscription) {
            nashiUnimplemented("Subscribers.Assign.receive(subscription:)")
        }

        public func receive(_ value: Input) -> Subscribers.Demand {
            nashiUnimplemented("Subscribers.Assign.receive(_:)")
        }

        public func receive(completion: Subscribers.Completion<Never>) {
            nashiUnimplemented("Subscribers.Assign.receive(completion:)")
        }

        public func cancel() {
            nashiUnimplemented("Subscribers.Assign.cancel()")
        }

        public var description: String {
            nashiUnimplemented("Subscribers.Assign.description")
        }

        public var customMirror: Mirror {
            nashiUnimplemented("Subscribers.Assign.customMirror")
        }

        public var playgroundDescription: Any {
            nashiUnimplemented("Subscribers.Assign.playgroundDescription")
        }
    }
}

extension Publisher where Failure == Never {
    /// Assigns each element to a property of an object and returns the cancellable.
    public func assign<Root>(to keyPath: ReferenceWritableKeyPath<Root, Output>, on object: Root) -> AnyCancellable {
        nashiUnimplemented("Publisher.assign(to:on:)")
    }
}
