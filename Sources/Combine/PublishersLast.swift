// SPDX-License-Identifier: Apache-2.0

import NashiRuntime

extension Publishers {
    /// A publisher that publishes the last element of its upstream once the upstream finished.
    public struct Last<Upstream>: Publisher where Upstream: Publisher {
        public typealias Output = Upstream.Output

        public typealias Failure = Upstream.Failure

        public let upstream: Upstream

        public init(upstream: Upstream) {
            nashiUnimplemented("Publishers.Last.init(upstream:)")
        }

        public func receive<S>(subscriber: S) where S: Subscriber, Upstream.Failure == S.Failure, Upstream.Output == S.Input {
            nashiUnimplemented("Publishers.Last.receive(subscriber:)")
        }
    }

    /// A publisher that publishes the last element of its upstream for which a closure returns true, once the upstream finished.
    public struct LastWhere<Upstream>: Publisher where Upstream: Publisher {
        public typealias Output = Upstream.Output

        public typealias Failure = Upstream.Failure

        public let upstream: Upstream

        public let predicate: (Upstream.Output) -> Bool

        public init(upstream: Upstream, predicate: @escaping (Upstream.Output) -> Bool) {
            nashiUnimplemented("Publishers.LastWhere.init(upstream:predicate:)")
        }

        public func receive<S>(subscriber: S) where S: Subscriber, Upstream.Failure == S.Failure, Upstream.Output == S.Input {
            nashiUnimplemented("Publishers.LastWhere.receive(subscriber:)")
        }
    }

    /// A publisher that publishes the last element of its upstream for which a closure that can throw returns true, once the upstream finished.
    public struct TryLastWhere<Upstream>: Publisher where Upstream: Publisher {
        public typealias Output = Upstream.Output

        public typealias Failure = any Error

        public let upstream: Upstream

        public let predicate: (Upstream.Output) throws -> Bool

        public init(upstream: Upstream, predicate: @escaping (Upstream.Output) throws -> Bool) {
            nashiUnimplemented("Publishers.TryLastWhere.init(upstream:predicate:)")
        }

        public func receive<S>(subscriber: S) where S: Subscriber, S.Failure == any Error, Upstream.Output == S.Input {
            nashiUnimplemented("Publishers.TryLastWhere.receive(subscriber:)")
        }
    }
}

extension Publishers.Last: Equatable where Upstream: Equatable {
    public static func == (lhs: Publishers.Last<Upstream>, rhs: Publishers.Last<Upstream>) -> Bool {
        nashiUnimplemented("Publishers.Last.==(_:_:)")
    }
}

extension Publisher {
    /// Publishes the last element of the upstream once the upstream finished.
    public func last() -> Publishers.Last<Self> {
        nashiUnimplemented("Publisher.last()")
    }

    /// Publishes the last element for which a closure returns true, once the upstream finished.
    public func last(where predicate: @escaping (Self.Output) -> Bool) -> Publishers.LastWhere<Self> {
        nashiUnimplemented("Publisher.last(where:)")
    }

    /// Publishes the last element for which a closure that can throw returns true, once the upstream finished.
    public func tryLast(where predicate: @escaping (Self.Output) throws -> Bool) -> Publishers.TryLastWhere<Self> {
        nashiUnimplemented("Publisher.tryLast(where:)")
    }
}
