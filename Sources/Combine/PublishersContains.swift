// SPDX-License-Identifier: Apache-2.0

import NashiRuntime

extension Publishers {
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

    public struct TryContainsWhere<Upstream>: Publisher where Upstream: Publisher {
        public typealias Output = Bool

        public typealias Failure = any Error

        public let upstream: Upstream

        public let predicate: (Upstream.Output) throws -> Bool

        public init(upstream: Upstream, predicate: @escaping (Upstream.Output) throws -> Bool) {
            nashiUnimplemented("Publishers.TryContainsWhere.init(upstream:predicate:)")
        }

        public func receive<S>(subscriber: S) where S: Subscriber, S.Input == Bool, S.Failure == any Error {
            nashiUnimplemented("Publishers.TryContainsWhere.receive(subscriber:)")
        }
    }
}

extension Publishers.Contains: Equatable where Upstream: Equatable {
    public static func == (lhs: Publishers.Contains<Upstream>, rhs: Publishers.Contains<Upstream>) -> Bool {
        nashiUnimplemented("Publishers.Contains.==(_:_:)")
    }
}

extension Publisher {
    public func contains(where predicate: @escaping (Self.Output) -> Bool) -> Publishers.ContainsWhere<Self> {
        nashiUnimplemented("Publisher.contains(where:)")
    }

    public func tryContains(where predicate: @escaping (Self.Output) throws -> Bool) -> Publishers.TryContainsWhere<Self> {
        nashiUnimplemented("Publisher.tryContains(where:)")
    }
}

extension Publisher where Self.Output: Equatable {
    public func contains(_ output: Self.Output) -> Publishers.Contains<Self> {
        nashiUnimplemented("Publisher.contains(_:)")
    }
}
