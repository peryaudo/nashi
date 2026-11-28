// SPDX-License-Identifier: Apache-2.0

import NashiRuntime

extension Publishers {
    /// A publisher that, when its upstream fails, continues with a publisher made from the failure.
    public struct Catch<Upstream, NewPublisher>: Publisher where Upstream: Publisher, NewPublisher: Publisher, Upstream.Output == NewPublisher.Output {
        public typealias Output = Upstream.Output

        public typealias Failure = NewPublisher.Failure

        public let upstream: Upstream

        public let handler: (Upstream.Failure) -> NewPublisher

        public init(upstream: Upstream, handler: @escaping (Upstream.Failure) -> NewPublisher) {
            nashiUnimplemented("Publishers.Catch.init(upstream:handler:)")
        }

        public func receive<S>(subscriber: S) where S: Subscriber, Upstream.Output == S.Input, NewPublisher.Failure == S.Failure {
            nashiUnimplemented("Publishers.Catch.receive(subscriber:)")
        }
    }
}

extension Publisher {
    /// Replaces this publisher, when it fails, with the publisher `handler` makes from the failure.
    public func `catch`<P>(_ handler: @escaping (Self.Failure) -> P) -> Publishers.Catch<Self, P> where P: Publisher, Self.Output == P.Output {
        nashiUnimplemented("Publisher.catch(_:)")
    }
}
