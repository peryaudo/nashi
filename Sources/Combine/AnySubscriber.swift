// SPDX-License-Identifier: Apache-2.0

import NashiRuntime

/// A subscriber that hides the type of the subscriber it wraps, or runs closures.
@frozen public struct AnySubscriber<Input, Failure>: Subscriber, CustomStringConvertible, CustomReflectable, CustomPlaygroundDisplayConvertible where Failure: Error {
    public init<S>(_ s: S) where Input == S.Input, Failure == S.Failure, S: Subscriber {
        nashiUnimplemented("AnySubscriber.init(_:)")
    }

    public init(
        receiveSubscription: ((any Subscription) -> Void)? = nil,
        receiveValue: ((Input) -> Subscribers.Demand)? = nil,
        receiveCompletion: ((Subscribers.Completion<Failure>) -> Void)? = nil
    ) {
        nashiUnimplemented("AnySubscriber.init(receiveSubscription:receiveValue:receiveCompletion:)")
    }

    public var combineIdentifier: CombineIdentifier {
        nashiUnimplemented("AnySubscriber.combineIdentifier")
    }

    public func receive(subscription: any Subscription) {
        nashiUnimplemented("AnySubscriber.receive(subscription:)")
    }

    public func receive(_ value: Input) -> Subscribers.Demand {
        nashiUnimplemented("AnySubscriber.receive(_:)")
    }

    public func receive(completion: Subscribers.Completion<Failure>) {
        nashiUnimplemented("AnySubscriber.receive(completion:)")
    }

    public var description: String {
        nashiUnimplemented("AnySubscriber.description")
    }

    public var customMirror: Mirror {
        nashiUnimplemented("AnySubscriber.customMirror")
    }

    public var playgroundDescription: Any {
        nashiUnimplemented("AnySubscriber.playgroundDescription")
    }
}
