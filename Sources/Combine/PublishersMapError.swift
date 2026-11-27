// SPDX-License-Identifier: Apache-2.0

import NashiRuntime

extension Publishers {
    /// A publisher that converts a failure of its upstream into another error.
    public struct MapError<Upstream, Failure>: Publisher where Upstream: Publisher, Failure: Error {
        public typealias Output = Upstream.Output

        public let upstream: Upstream

        public let transform: (Upstream.Failure) -> Failure

        public init(upstream: Upstream, transform: @escaping (Upstream.Failure) -> Failure) {
            nashiUnimplemented("Publishers.MapError.init(upstream:transform:)")
        }

        public init(upstream: Upstream, _ map: @escaping (Upstream.Failure) -> Failure) {
            nashiUnimplemented("Publishers.MapError.init(upstream:_:)")
        }

        public func receive<S>(subscriber: S) where S: Subscriber, Failure == S.Failure, Upstream.Output == S.Input {
            nashiUnimplemented("Publishers.MapError.receive(subscriber:)")
        }
    }
}

extension Publisher {
    /// Converts a failure into another error.
    public func mapError<E>(_ transform: @escaping (Self.Failure) -> E) -> Publishers.MapError<Self, E> where E: Error {
        nashiUnimplemented("Publisher.mapError(_:)")
    }
}
