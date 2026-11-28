// SPDX-License-Identifier: Apache-2.0

import NashiRuntime

extension Publishers {
    /// A publisher that drops the elements of its upstream until a second publisher produces an element.
    public struct DropUntilOutput<Upstream, Other>: Publisher where Upstream: Publisher, Other: Publisher, Upstream.Failure == Other.Failure {
        public typealias Output = Upstream.Output

        public typealias Failure = Upstream.Failure

        public let upstream: Upstream

        public let other: Other

        public init(upstream: Upstream, other: Other) {
            nashiUnimplemented("Publishers.DropUntilOutput.init(upstream:other:)")
        }

        public func receive<S>(subscriber: S) where S: Subscriber, Upstream.Failure == S.Failure, Upstream.Output == S.Input {
            nashiUnimplemented("Publishers.DropUntilOutput.receive(subscriber:)")
        }
    }
}

extension Publishers.DropUntilOutput: Equatable where Upstream: Equatable, Other: Equatable {
    public static func == (lhs: Publishers.DropUntilOutput<Upstream, Other>, rhs: Publishers.DropUntilOutput<Upstream, Other>) -> Bool {
        nashiUnimplemented("Publishers.DropUntilOutput.==(_:_:)")
    }
}

extension Publisher {
    /// Drops the elements of the upstream until the given publisher produces an element.
    public func drop<P>(untilOutputFrom publisher: P) -> Publishers.DropUntilOutput<Self, P> where P: Publisher, Self.Failure == P.Failure {
        nashiUnimplemented("Publisher.drop(untilOutputFrom:)")
    }
}
