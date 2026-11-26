// SPDX-License-Identifier: Apache-2.0

import NashiRuntime

/// The publisher of the changes of an observable object.
public final class ObservableObjectPublisher: Publisher {
    public typealias Output = Void
    public typealias Failure = Never

    public init() {
        nashiUnimplemented("ObservableObjectPublisher.init()")
    }

    public func receive<S>(subscriber: S) where S: Subscriber, S.Failure == Never, S.Input == Void {
        nashiUnimplemented("ObservableObjectPublisher.receive(subscriber:)")
    }

    public func send() {
        nashiUnimplemented("ObservableObjectPublisher.send()")
    }
}
