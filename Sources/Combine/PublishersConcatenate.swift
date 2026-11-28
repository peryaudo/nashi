// SPDX-License-Identifier: Apache-2.0

import NashiRuntime

extension Publishers {
    /// A publisher that publishes all elements of one publisher before those of another.
    public struct Concatenate<Prefix, Suffix>: Publisher where Prefix: Publisher, Suffix: Publisher, Prefix.Failure == Suffix.Failure, Prefix.Output == Suffix.Output {
        public typealias Output = Suffix.Output

        public typealias Failure = Suffix.Failure

        public let prefix: Prefix

        public let suffix: Suffix

        public init(prefix: Prefix, suffix: Suffix) {
            nashiUnimplemented("Publishers.Concatenate.init(prefix:suffix:)")
        }

        public func receive<S>(subscriber: S) where S: Subscriber, Suffix.Failure == S.Failure, Suffix.Output == S.Input {
            nashiUnimplemented("Publishers.Concatenate.receive(subscriber:)")
        }
    }
}

extension Publishers.Concatenate: Equatable where Prefix: Equatable, Suffix: Equatable {
    public static func == (lhs: Publishers.Concatenate<Prefix, Suffix>, rhs: Publishers.Concatenate<Prefix, Suffix>) -> Bool {
        nashiUnimplemented("Publishers.Concatenate.==(_:_:)")
    }
}

extension Publisher {
    /// Publishes the given elements after the elements of the upstream.
    public func append(_ elements: Self.Output...) -> Publishers.Concatenate<Self, Publishers.Sequence<[Self.Output], Self.Failure>> {
        nashiUnimplemented("Publisher.append(_:)")
    }

    /// Publishes the elements of the given sequence after the elements of the upstream.
    public func append<S>(_ elements: S) -> Publishers.Concatenate<Self, Publishers.Sequence<S, Self.Failure>> where S: Sequence, Self.Output == S.Element {
        nashiUnimplemented("Publisher.append(_:)")
    }

    /// Publishes the elements of the given publisher after the elements of the upstream.
    public func append<P>(_ publisher: P) -> Publishers.Concatenate<Self, P> where P: Publisher, Self.Failure == P.Failure, Self.Output == P.Output {
        nashiUnimplemented("Publisher.append(_:)")
    }

    /// Publishes the given elements before the elements of the upstream.
    public func prepend(_ elements: Self.Output...) -> Publishers.Concatenate<Publishers.Sequence<[Self.Output], Self.Failure>, Self> {
        nashiUnimplemented("Publisher.prepend(_:)")
    }

    /// Publishes the elements of the given sequence before the elements of the upstream.
    public func prepend<S>(_ elements: S) -> Publishers.Concatenate<Publishers.Sequence<S, Self.Failure>, Self> where S: Sequence, Self.Output == S.Element {
        nashiUnimplemented("Publisher.prepend(_:)")
    }

    /// Publishes the elements of the given publisher before the elements of the upstream.
    public func prepend<P>(_ publisher: P) -> Publishers.Concatenate<P, Self> where P: Publisher, Self.Failure == P.Failure, Self.Output == P.Output {
        nashiUnimplemented("Publisher.prepend(_:)")
    }
}
