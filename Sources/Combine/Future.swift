// SPDX-License-Identifier: Apache-2.0

import NashiRuntime

/// A publisher that produces one value and then finishes, or fails.
public final class Future<Output, Failure>: Publisher where Failure: Error {
    public typealias Promise = (Result<Output, Failure>) -> Void

    public init(_ attemptToFulfill: @escaping (@escaping Promise) -> Void) {
        nashiUnimplemented("Future.init(_:)")
    }

    public func receive<S>(subscriber: S) where S: Subscriber, Output == S.Input, Failure == S.Failure {
        nashiUnimplemented("Future.receive(subscriber:)")
    }
}

extension Future where Failure == Never {
    public final var value: Output {
        get async {
            nashiUnimplemented("Future.value")
        }
    }
}

extension Future {
    public final var value: Output {
        get async throws {
            nashiUnimplemented("Future.value")
        }
    }
}
