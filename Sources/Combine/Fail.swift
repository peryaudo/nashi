// SPDX-License-Identifier: Apache-2.0

import NashiRuntime

/// A publisher that ends at once with an error.
public struct Fail<Output, Failure>: Publisher where Failure: Error {
    public var error: Failure {
        nashiUnimplemented("Fail.error")
    }

    public init(error: Failure) {
        nashiUnimplemented("Fail.init(error:)")
    }

    public init(outputType: Output.Type, failure: Failure) {
        nashiUnimplemented("Fail.init(outputType:failure:)")
    }

    public func receive<S>(subscriber: S) where S: Subscriber, Failure == S.Failure, Output == S.Input {
        nashiUnimplemented("Fail.receive(subscriber:)")
    }
}

extension Fail: Equatable where Failure: Equatable {
    public static func == (lhs: Fail<Output, Failure>, rhs: Fail<Output, Failure>) -> Bool {
        nashiUnimplemented("Fail.==(_:_:)")
    }
}
