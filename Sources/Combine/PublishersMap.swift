// SPDX-License-Identifier: Apache-2.0

import NashiRuntime

extension Publishers {
    /// A publisher that transforms every element of its upstream with a closure.
    public struct Map<Upstream, Output>: Publisher where Upstream: Publisher {
        public typealias Failure = Upstream.Failure

        public let upstream: Upstream

        public let transform: (Upstream.Output) -> Output

        public init(upstream: Upstream, transform: @escaping (Upstream.Output) -> Output) {
            nashiUnimplemented("Publishers.Map.init(upstream:transform:)")
        }

        public func receive<S>(subscriber: S) where S: Subscriber, Output == S.Input, Upstream.Failure == S.Failure {
            nashiUnimplemented("Publishers.Map.receive(subscriber:)")
        }
    }

    /// A publisher that transforms every element of its upstream with a closure that can throw.
    public struct TryMap<Upstream, Output>: Publisher where Upstream: Publisher {
        public typealias Failure = any Error

        public let upstream: Upstream

        public let transform: (Upstream.Output) throws -> Output

        public init(upstream: Upstream, transform: @escaping (Upstream.Output) throws -> Output) {
            nashiUnimplemented("Publishers.TryMap.init(upstream:transform:)")
        }

        public func receive<S>(subscriber: S) where S: Subscriber, Output == S.Input, S.Failure == any Error {
            nashiUnimplemented("Publishers.TryMap.receive(subscriber:)")
        }
    }
}

extension Publishers.Map {
    public func map<T>(_ transform: @escaping (Output) -> T) -> Publishers.Map<Upstream, T> {
        nashiUnimplemented("Publishers.Map.map(_:)")
    }

    public func tryMap<T>(_ transform: @escaping (Output) throws -> T) -> Publishers.TryMap<Upstream, T> {
        nashiUnimplemented("Publishers.Map.tryMap(_:)")
    }
}

extension Publishers.TryMap {
    public func map<T>(_ transform: @escaping (Output) -> T) -> Publishers.TryMap<Upstream, T> {
        nashiUnimplemented("Publishers.TryMap.map(_:)")
    }

    public func tryMap<T>(_ transform: @escaping (Output) throws -> T) -> Publishers.TryMap<Upstream, T> {
        nashiUnimplemented("Publishers.TryMap.tryMap(_:)")
    }
}

extension Publisher {
    /// Transforms every element with a closure.
    public func map<T>(_ transform: @escaping (Self.Output) -> T) -> Publishers.Map<Self, T> {
        nashiUnimplemented("Publisher.map(_:)")
    }

    /// Transforms every element with a closure that can throw.
    public func tryMap<T>(_ transform: @escaping (Self.Output) throws -> T) -> Publishers.TryMap<Self, T> {
        nashiUnimplemented("Publisher.tryMap(_:)")
    }

    /// Replaces the elements that are nil with an element.
    public func replaceNil<T>(with output: T) -> Publishers.Map<Self, T> where Self.Output == T? {
        nashiUnimplemented("Publisher.replaceNil(with:)")
    }
}
