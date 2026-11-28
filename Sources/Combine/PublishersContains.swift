// SPDX-License-Identifier: Apache-2.0

import NashiRuntime

extension Publishers {
    /// A publisher that publishes whether its upstream sent an element equal to a given one.
    public struct Contains<Upstream>: Publisher where Upstream: Publisher, Upstream.Output: Equatable {
        public typealias Output = Bool

        public typealias Failure = Upstream.Failure

        public let upstream: Upstream

        public let output: Upstream.Output

        public init(upstream: Upstream, output: Upstream.Output) {
            nashiUnimplemented("Publishers.Contains.init(upstream:output:)")
        }

        public func receive<S>(subscriber: S) where S: Subscriber, Upstream.Failure == S.Failure, S.Input == Bool {
            nashiUnimplemented("Publishers.Contains.receive(subscriber:)")
        }
    }

    /// A publisher that publishes whether its upstream sent an element for which a closure returns true.
    public struct ContainsWhere<Upstream>: Publisher where Upstream: Publisher {
        public typealias Output = Bool

        public typealias Failure = Upstream.Failure

        public let upstream: Upstream

        public let predicate: (Upstream.Output) -> Bool

        public init(upstream: Upstream, predicate: @escaping (Upstream.Output) -> Bool) {
            nashiUnimplemented("Publishers.ContainsWhere.init(upstream:predicate:)")
        }

        public func receive<S>(subscriber: S) where S: Subscriber, Upstream.Failure == S.Failure, S.Input == Bool {
            nashiUnimplemented("Publishers.ContainsWhere.receive(subscriber:)")
        }
    }

    /// A publisher that publishes whether its upstream sent an element for which a closure that can throw returns true.
    public struct TryContainsWhere<Upstream>: Publisher where Upstream: Publisher {
        public typealias Output = Bool

        public typealias Failure = any Error

        public let upstream: Upstream

        public let predicate: (Upstream.Output) throws -> Bool

        public init(upstream: Upstream, predicate: @escaping (Upstream.Output) throws -> Bool) {
            nashiUnimplemented("Publishers.TryContainsWhere.init(upstream:predicate:)")
        }

        public func receive<S>(subscriber: S) where S: Subscriber, S.Failure == any Error, S.Input == Bool {
            nashiUnimplemented("Publishers.TryContainsWhere.receive(subscriber:)")
        }
    }
}

extension Publishers.Contains: Equatable where Upstream: Equatable {
    public static func == (lhs: Publishers.Contains<Upstream>, rhs: Publishers.Contains<Upstream>) -> Bool {
        nashiUnimplemented("Publishers.Contains.==(_:_:)")
    }
}

extension Publisher where Self.Output: Equatable {
    /// Publishes whether the upstream sends an element equal to the given one.
    public func contains(_ output: Self.Output) -> Publishers.Contains<Self> {
        nashiUnimplemented("Publisher.contains(_:)")
    }
}

extension Publisher {
    /// Publishes whether the upstream sends an element for which a closure returns true.
    public func contains(where predicate: @escaping (Self.Output) -> Bool) -> Publishers.ContainsWhere<Self> {
        nashiUnimplemented("Publisher.contains(where:)")
    }

    /// Publishes whether the upstream sends an element for which a closure that can throw returns true.
    public func tryContains(where predicate: @escaping (Self.Output) throws -> Bool) -> Publishers.TryContainsWhere<Self> {
        nashiUnimplemented("Publisher.tryContains(where:)")
    }
}
