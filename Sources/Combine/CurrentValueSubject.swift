// SPDX-License-Identifier: Apache-2.0

import NashiRuntime

/// A subject that keeps the latest value and publishes each new one.
public final class CurrentValueSubject<Output, Failure>: Subject where Failure: Error {
    public var value: Output {
        get {
            nashiUnimplemented("CurrentValueSubject.value")
        }
        set {
            nashiUnimplemented("CurrentValueSubject.value")
        }
    }

    public init(_ value: Output) {
        nashiUnimplemented("CurrentValueSubject.init(_:)")
    }

    public func send(subscription: any Subscription) {
        nashiUnimplemented("CurrentValueSubject.send(subscription:)")
    }

    public func receive<S>(subscriber: S) where S: Subscriber, Failure == S.Failure, Output == S.Input {
        nashiUnimplemented("CurrentValueSubject.receive(subscriber:)")
    }

    public func send(_ input: Output) {
        nashiUnimplemented("CurrentValueSubject.send(_:)")
    }

    public func send(completion: Subscribers.Completion<Failure>) {
        nashiUnimplemented("CurrentValueSubject.send(completion:)")
    }
}
