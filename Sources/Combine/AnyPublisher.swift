// SPDX-License-Identifier: Apache-2.0

import NashiRuntime

/// A publisher that hides the type of the publisher it wraps.
@frozen public struct AnyPublisher<Output, Failure>: CustomStringConvertible, CustomPlaygroundDisplayConvertible where Failure: Error {
    public var description: String {
        nashiUnimplemented("AnyPublisher.description")
    }

    public var playgroundDescription: Any {
        nashiUnimplemented("AnyPublisher.playgroundDescription")
    }

    public init<P>(_ publisher: P) where P: Publisher, Output == P.Output, Failure == P.Failure {
        nashiUnimplemented("AnyPublisher.init(_:)")
    }
}

extension AnyPublisher: Publisher {
    public func receive<S>(subscriber: S) where S: Subscriber, Failure == S.Failure, Output == S.Input {
        nashiUnimplemented("AnyPublisher.receive(subscriber:)")
    }
}

extension Publisher {
    /// Wraps the publisher in an `AnyPublisher` of its output and failure types.
    public func eraseToAnyPublisher() -> AnyPublisher<Output, Failure> {
        nashiUnimplemented("Publisher.eraseToAnyPublisher()")
    }
}
