// SPDX-License-Identifier: Apache-2.0

import NashiRuntime

extension Publishers {
    /// A publisher that publishes the results of a closure that are not nil.
    public struct CompactMap<Upstream, Output>: Publisher where Upstream: Publisher {
        public typealias Failure = Upstream.Failure

        public let upstream: Upstream

        public let transform: (Upstream.Output) -> Output?

        public init(upstream: Upstream, transform: @escaping (Upstream.Output) -> Output?) {
            nashiUnimplemented("Publishers.CompactMap.init(upstream:transform:)")
        }

        public func receive<S>(subscriber: S) where S: Subscriber, Output == S.Input, Upstream.Failure == S.Failure {
            nashiUnimplemented("Publishers.CompactMap.receive(subscriber:)")
        }
    }

    /// A publisher that publishes the results of a closure that can throw that are not nil.
    public struct TryCompactMap<Upstream, Output>: Publisher where Upstream: Publisher {
        public typealias Failure = any Error

        public let upstream: Upstream

        public let transform: (Upstream.Output) throws -> Output?

        public init(upstream: Upstream, transform: @escaping (Upstream.Output) throws -> Output?) {
            nashiUnimplemented("Publishers.TryCompactMap.init(upstream:transform:)")
        }

        public func receive<S>(subscriber: S) where S: Subscriber, Output == S.Input, S.Failure == any Error {
            nashiUnimplemented("Publishers.TryCompactMap.receive(subscriber:)")
        }
    }
}

extension Publishers.CompactMap {
    public func compactMap<T>(_ transform: @escaping (Output) -> T?) -> Publishers.CompactMap<Upstream, T> {
        nashiUnimplemented("Publishers.CompactMap.compactMap(_:)")
    }

    public func map<T>(_ transform: @escaping (Output) -> T) -> Publishers.CompactMap<Upstream, T> {
        nashiUnimplemented("Publishers.CompactMap.map(_:)")
    }
}

extension Publishers.TryCompactMap {
    public func compactMap<T>(_ transform: @escaping (Output) throws -> T?) -> Publishers.TryCompactMap<Upstream, T> {
        nashiUnimplemented("Publishers.TryCompactMap.compactMap(_:)")
    }
}

extension Publisher {
    /// Publishes the results of a closure that are not nil.
    public func compactMap<T>(_ transform: @escaping (Self.Output) -> T?) -> Publishers.CompactMap<Self, T> {
        nashiUnimplemented("Publisher.compactMap(_:)")
    }

    /// Publishes the results of a closure that can throw that are not nil.
    public func tryCompactMap<T>(_ transform: @escaping (Self.Output) throws -> T?) -> Publishers.TryCompactMap<Self, T> {
        nashiUnimplemented("Publisher.tryCompactMap(_:)")
    }
}
