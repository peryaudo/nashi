// SPDX-License-Identifier: Apache-2.0

import NashiRuntime

/// A publisher that outside callers feed with values, completions, and subscriptions.
public protocol Subject<Output, Failure>: AnyObject, Publisher {
    func send(_ value: Output)

    func send(completion: Subscribers.Completion<Failure>)

    func send(subscription: any Subscription)
}

extension Subject where Output == Void {
    /// Sends the one value a subject of `Void` has.
    public func send() {
        nashiUnimplemented("Subject.send()")
    }
}

extension Publisher {
    /// Attaches a subject to the publisher and returns the cancellable of that attachment.
    public func subscribe<S>(_ subject: S) -> AnyCancellable where S: Subject, Failure == S.Failure, Output == S.Output {
        nashiUnimplemented("Publisher.subscribe(_:)")
    }
}

extension AnySubscriber {
    /// Erases a subject to a subscriber of its output.
    public init<S>(_ s: S) where S: Subject, Input == S.Output, Failure == S.Failure {
        nashiUnimplemented("AnySubscriber.init(_:)")
    }
}
