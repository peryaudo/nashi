// SPDX-License-Identifier: Apache-2.0

/// A publisher that hides the type of the publisher it wraps.
@frozen public struct AnyPublisher<Output, Failure>: CustomStringConvertible, CustomPlaygroundDisplayConvertible where Failure: Error {
    private let base: any Publisher<Output, Failure>

    /// The oracle's text, whatever the wrapped publisher (docs/spec/Combine/Subjects.md).
    public var description: String {
        "AnyPublisher"
    }

    public var playgroundDescription: Any {
        description
    }

    public init<P>(_ publisher: P) where P: Publisher, Output == P.Output, Failure == P.Failure {
        base = publisher
    }
}

extension AnyPublisher: Publisher {
    public func receive<S>(subscriber: S) where S: Subscriber, Failure == S.Failure, Output == S.Input {
        base.receive(subscriber: subscriber)
    }
}

extension Publisher {
    /// Wraps the publisher in an `AnyPublisher` of its output and failure types.
    public func eraseToAnyPublisher() -> AnyPublisher<Output, Failure> {
        AnyPublisher(self)
    }
}
