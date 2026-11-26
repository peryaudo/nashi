// SPDX-License-Identifier: Apache-2.0

import NashiRuntime

/// A publisher that publishes no element and may finish at once.
public struct Empty<Output, Failure>: Publisher, Equatable where Failure: Error {
    public var completeImmediately: Bool {
        nashiUnimplemented("Empty.completeImmediately")
    }

    public init(completeImmediately: Bool = true) {
        nashiUnimplemented("Empty.init(completeImmediately:)")
    }

    public init(completeImmediately: Bool = true, outputType: Output.Type, failureType: Failure.Type) {
        nashiUnimplemented("Empty.init(completeImmediately:outputType:failureType:)")
    }

    public func receive<S>(subscriber: S) where S: Subscriber, Failure == S.Failure, Output == S.Input {
        nashiUnimplemented("Empty.receive(subscriber:)")
    }

    public static func == (lhs: Empty<Output, Failure>, rhs: Empty<Output, Failure>) -> Bool {
        nashiUnimplemented("Empty.==(_:_:)")
    }
}
