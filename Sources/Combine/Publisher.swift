// SPDX-License-Identifier: Apache-2.0

import NashiRuntime

/// A type that delivers a sequence of values over time to its subscribers.
public protocol Publisher<Output, Failure> {
    associatedtype Output
    associatedtype Failure: Error

    func receive<S>(subscriber: S) where S: Subscriber, Self.Failure == S.Failure, Self.Output == S.Input
}

extension Publisher {
    public func subscribe<S>(_ subscriber: S) where S: Subscriber, Self.Failure == S.Failure, Self.Output == S.Input {
        nashiUnimplemented("Publisher.subscribe(_:)")
    }
}
