// SPDX-License-Identifier: Apache-2.0

extension Publishers {
    /// A publisher that converts a failure of its upstream into another error.
    public struct MapError<Upstream, Failure>: Publisher where Upstream: Publisher, Failure: Error {
        public typealias Output = Upstream.Output

        public let upstream: Upstream

        public let transform: (Upstream.Failure) -> Failure

        public init(upstream: Upstream, transform: @escaping (Upstream.Failure) -> Failure) {
            self.upstream = upstream
            self.transform = transform
        }

        public init(upstream: Upstream, _ map: @escaping (Upstream.Failure) -> Failure) {
            self.upstream = upstream
            self.transform = map
        }

        public func receive<S>(subscriber: S) where S: Subscriber, Failure == S.Failure, Upstream.Output == S.Input {
            upstream.subscribe(ForwardingSubscriber<Upstream.Output, Upstream.Failure, S>(name: "MapError", downstream: subscriber, value: { $0 }, failure: transform))
        }
    }
}

extension Publisher {
    /// Converts a failure into another error.
    public func mapError<E>(_ transform: @escaping (Self.Failure) -> E) -> Publishers.MapError<Self, E> where E: Error {
        Publishers.MapError(upstream: self, transform: transform)
    }
}
