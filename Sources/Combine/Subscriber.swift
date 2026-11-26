// SPDX-License-Identifier: Apache-2.0

import NashiRuntime

/// A type that receives the elements and life cycle events of a publisher.
public protocol Subscriber<Input, Failure>: CustomCombineIdentifierConvertible {
    associatedtype Input
    associatedtype Failure: Error

    func receive(subscription: any Subscription)
    func receive(_ input: Self.Input) -> Subscribers.Demand
    func receive(completion: Subscribers.Completion<Self.Failure>)
}

extension Subscriber where Self.Input == () {
    public func receive() -> Subscribers.Demand {
        nashiUnimplemented("Subscriber.receive()")
    }
}
