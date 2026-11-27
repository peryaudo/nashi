// SPDX-License-Identifier: Apache-2.0

import NashiRuntime

extension Publishers {
    /// A publisher that hands a closure each element of its upstream with the closure's last result.
    public struct Scan<Upstream, Output>: Publisher where Upstream: Publisher {
        public typealias Failure = Upstream.Failure

        public let upstream: Upstream

        public let initialResult: Output

        public let nextPartialResult: (Output, Upstream.Output) -> Output

        public init(upstream: Upstream, initialResult: Output, nextPartialResult: @escaping (Output, Upstream.Output) -> Output) {
            nashiUnimplemented("Publishers.Scan.init(upstream:initialResult:nextPartialResult:)")
        }

        public func receive<S>(subscriber: S) where S: Subscriber, Output == S.Input, Upstream.Failure == S.Failure {
            nashiUnimplemented("Publishers.Scan.receive(subscriber:)")
        }
    }

    /// A publisher that hands a closure that can throw each element of its upstream with the closure's last result.
    public struct TryScan<Upstream, Output>: Publisher where Upstream: Publisher {
        public typealias Failure = any Error

        public let upstream: Upstream

        public let initialResult: Output

        public let nextPartialResult: (Output, Upstream.Output) throws -> Output

        public init(upstream: Upstream, initialResult: Output, nextPartialResult: @escaping (Output, Upstream.Output) throws -> Output) {
            nashiUnimplemented("Publishers.TryScan.init(upstream:initialResult:nextPartialResult:)")
        }

        public func receive<S>(subscriber: S) where S: Subscriber, Output == S.Input, S.Failure == any Error {
            nashiUnimplemented("Publishers.TryScan.receive(subscriber:)")
        }
    }
}

extension Publisher {
    /// Transforms every element with a closure that also receives its own last result.
    public func scan<T>(_ initialResult: T, _ nextPartialResult: @escaping (T, Self.Output) -> T) -> Publishers.Scan<Self, T> {
        nashiUnimplemented("Publisher.scan(_:_:)")
    }

    /// Transforms every element with a closure that can throw and also receives its own last result.
    public func tryScan<T>(_ initialResult: T, _ nextPartialResult: @escaping (T, Self.Output) throws -> T) -> Publishers.TryScan<Self, T> {
        nashiUnimplemented("Publisher.tryScan(_:_:)")
    }
}
