// SPDX-License-Identifier: Apache-2.0

import NashiRuntime

extension Publishers {
    /// A publisher that republishes the first element of its upstream and then finishes.
    public struct First<Upstream>: Publisher where Upstream: Publisher {
        public typealias Output = Upstream.Output

        public typealias Failure = Upstream.Failure

        public let upstream: Upstream

        public init(upstream: Upstream) {
            nashiUnimplemented("Publishers.First.init(upstream:)")
        }

        public func receive<S>(subscriber: S) where S: Subscriber, Upstream.Failure == S.Failure, Upstream.Output == S.Input {
            nashiUnimplemented("Publishers.First.receive(subscriber:)")
        }
    }

    /// A publisher that republishes the first element of its upstream for which a closure returns true.
    public struct FirstWhere<Upstream>: Publisher where Upstream: Publisher {
        public typealias Output = Upstream.Output

        public typealias Failure = Upstream.Failure

        public let upstream: Upstream

        public let predicate: (Upstream.Output) -> Bool

        public init(upstream: Upstream, predicate: @escaping (Upstream.Output) -> Bool) {
            nashiUnimplemented("Publishers.FirstWhere.init(upstream:predicate:)")
        }

        public func receive<S>(subscriber: S) where S: Subscriber, Upstream.Failure == S.Failure, Upstream.Output == S.Input {
            nashiUnimplemented("Publishers.FirstWhere.receive(subscriber:)")
        }
    }

    /// A publisher that republishes the first element of its upstream for which a closure that can throw returns true.
    public struct TryFirstWhere<Upstream>: Publisher where Upstream: Publisher {
        public typealias Output = Upstream.Output

        public typealias Failure = any Error

        public let upstream: Upstream

        public let predicate: (Upstream.Output) throws -> Bool

        public init(upstream: Upstream, predicate: @escaping (Upstream.Output) throws -> Bool) {
            nashiUnimplemented("Publishers.TryFirstWhere.init(upstream:predicate:)")
        }

        public func receive<S>(subscriber: S) where S: Subscriber, S.Failure == any Error, Upstream.Output == S.Input {
            nashiUnimplemented("Publishers.TryFirstWhere.receive(subscriber:)")
        }
    }
}

extension Publishers.First: Equatable where Upstream: Equatable {
    public static func == (lhs: Publishers.First<Upstream>, rhs: Publishers.First<Upstream>) -> Bool {
        nashiUnimplemented("Publishers.First.==(_:_:)")
    }
}

extension Publisher {
    /// Republishes the first element of the upstream and then finishes.
    public func first() -> Publishers.First<Self> {
        nashiUnimplemented("Publisher.first()")
    }

    /// Republishes the first element for which a closure returns true and then finishes.
    public func first(where predicate: @escaping (Self.Output) -> Bool) -> Publishers.FirstWhere<Self> {
        nashiUnimplemented("Publisher.first(where:)")
    }

    /// Republishes the first element for which a closure that can throw returns true and then finishes.
    public func tryFirst(where predicate: @escaping (Self.Output) throws -> Bool) -> Publishers.TryFirstWhere<Self> {
        nashiUnimplemented("Publisher.tryFirst(where:)")
    }
}
