// SPDX-License-Identifier: Apache-2.0

import NashiRuntime

/// A publisher that runs a closure for each subscriber to make the publisher that serves it.
public struct Deferred<DeferredPublisher>: Publisher where DeferredPublisher: Publisher {
    public typealias Output = DeferredPublisher.Output
    public typealias Failure = DeferredPublisher.Failure

    public let createPublisher: () -> DeferredPublisher

    public init(createPublisher: @escaping () -> DeferredPublisher) {
        nashiUnimplemented("Deferred.init(createPublisher:)")
    }

    public func receive<S>(subscriber: S)
    where S: Subscriber, DeferredPublisher.Failure == S.Failure, DeferredPublisher.Output == S.Input {
        nashiUnimplemented("Deferred.receive(subscriber:)")
    }
}
