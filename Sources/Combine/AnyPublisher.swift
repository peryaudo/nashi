// SPDX-License-Identifier: Apache-2.0

@usableFromInline
internal final class PublisherBox<Output, Failure: Error> {
    let publisher: any Publisher<Output, Failure>

    init<P: Publisher>(_ publisher: P) where P.Output == Output, P.Failure == Failure {
        self.publisher = publisher
    }
}

/// A publisher that hides the type of the publisher it wraps.
@frozen public struct AnyPublisher<Output, Failure>: CustomStringConvertible, CustomPlaygroundDisplayConvertible where Failure: Error {
    private let base: PublisherBox<Output, Failure>

    /// The oracle's text, whatever the wrapped publisher (docs/spec/Combine/Subjects.md).
    public var description: String {
        "AnyPublisher"
    }

    public var playgroundDescription: Any {
        description
    }

    public init<P>(_ publisher: P) where P: Publisher, Output == P.Output, Failure == P.Failure {
        base = PublisherBox(publisher)
    }
}

extension AnyPublisher: Publisher {
    public func receive<S>(subscriber: S) where S: Subscriber, Failure == S.Failure, Output == S.Input {
        base.publisher.receive(subscriber: subscriber)
    }
}

extension Publisher {
    /// Wraps the publisher in an `AnyPublisher` of its output and failure types.
    public func eraseToAnyPublisher() -> AnyPublisher<Output, Failure> {
        AnyPublisher(self)
    }
}
