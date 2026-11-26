// SPDX-License-Identifier: Apache-2.0

import NashiRuntime

/// A subject that hands each value it is sent to its subscribers and keeps none.
public final class PassthroughSubject<Output, Failure>: Subject where Failure: Error {
    public init() {
        nashiUnimplemented("PassthroughSubject.init()")
    }

    public func send(subscription: any Subscription) {
        nashiUnimplemented("PassthroughSubject.send(subscription:)")
    }

    public func receive<S>(subscriber: S) where S: Subscriber, Failure == S.Failure, Output == S.Input {
        nashiUnimplemented("PassthroughSubject.receive(subscriber:)")
    }

    public func send(_ input: Output) {
        nashiUnimplemented("PassthroughSubject.send(_:)")
    }

    public func send(completion: Subscribers.Completion<Failure>) {
        nashiUnimplemented("PassthroughSubject.send(completion:)")
    }
}
