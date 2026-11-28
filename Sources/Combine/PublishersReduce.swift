// SPDX-License-Identifier: Apache-2.0

import NashiRuntime

extension Publishers {
    /// A publisher that accumulates the elements of its upstream with a closure and publishes the result when the upstream finishes.
    public struct Reduce<Upstream, Output>: Publisher where Upstream: Publisher {
        public typealias Failure = Upstream.Failure

        public let upstream: Upstream

        public let initial: Output

        public let nextPartialResult: (Output, Upstream.Output) -> Output

        public init(upstream: Upstream, initial: Output, nextPartialResult: @escaping (Output, Upstream.Output) -> Output) {
            nashiUnimplemented("Publishers.Reduce.init(upstream:initial:nextPartialResult:)")
        }

        public func receive<S>(subscriber: S) where S: Subscriber, Output == S.Input, Upstream.Failure == S.Failure {
            nashiUnimplemented("Publishers.Reduce.receive(subscriber:)")
        }
    }

    /// A publisher that accumulates the elements of its upstream with a closure that can throw and publishes the result when the upstream finishes.
    public struct TryReduce<Upstream, Output>: Publisher where Upstream: Publisher {
        public typealias Failure = any Error

        public let upstream: Upstream

        public let initial: Output

        public let nextPartialResult: (Output, Upstream.Output) throws -> Output

        public init(upstream: Upstream, initial: Output, nextPartialResult: @escaping (Output, Upstream.Output) throws -> Output) {
            nashiUnimplemented("Publishers.TryReduce.init(upstream:initial:nextPartialResult:)")
        }

        public func receive<S>(subscriber: S) where S: Subscriber, Output == S.Input, S.Failure == any Error {
            nashiUnimplemented("Publishers.TryReduce.receive(subscriber:)")
        }
    }
}

extension Publisher {
    /// Accumulates the elements with a closure and publishes the result when the upstream finishes.
    public func reduce<T>(_ initialResult: T, _ nextPartialResult: @escaping (T, Self.Output) -> T) -> Publishers.Reduce<Self, T> {
        nashiUnimplemented("Publisher.reduce(_:_:)")
    }

    /// Accumulates the elements with a closure that can throw and publishes the result when the upstream finishes.
    public func tryReduce<T>(_ initialResult: T, _ nextPartialResult: @escaping (T, Self.Output) throws -> T) -> Publishers.TryReduce<Self, T> {
        nashiUnimplemented("Publisher.tryReduce(_:_:)")
    }
}
