// SPDX-License-Identifier: Apache-2.0

import NashiRuntime

/// A publisher that gives each subscriber one element and then finishes.
public struct Just<Output>: Publisher {
    public typealias Failure = Never

    public var output: Output {
        nashiUnimplemented("Just.output")
    }

    public init(_ output: Output) {
        nashiUnimplemented("Just.init(_:)")
    }

    public func receive<S>(subscriber: S) where S: Subscriber, S.Failure == Never, Output == S.Input {
        nashiUnimplemented("Just.receive(subscriber:)")
    }
}

extension Just: Equatable where Output: Equatable {
    public static func == (lhs: Just<Output>, rhs: Just<Output>) -> Bool {
        nashiUnimplemented("Just.==(_:_:)")
    }
}
