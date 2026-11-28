// SPDX-License-Identifier: Apache-2.0

import NashiRuntime

extension Publishers {
    /// A publisher that publishes whether a closure returns true for every element of its upstream.
    public struct AllSatisfy<Upstream>: Publisher where Upstream: Publisher {
        public typealias Output = Bool

        public typealias Failure = Upstream.Failure

        public let upstream: Upstream

        public let predicate: (Upstream.Output) -> Bool

        public init(upstream: Upstream, predicate: @escaping (Upstream.Output) -> Bool) {
            nashiUnimplemented("Publishers.AllSatisfy.init(upstream:predicate:)")
        }

        public func receive<S>(subscriber: S) where S: Subscriber, Upstream.Failure == S.Failure, S.Input == Bool {
            nashiUnimplemented("Publishers.AllSatisfy.receive(subscriber:)")
        }
    }

    /// A publisher that publishes whether a closure that can throw returns true for every element of its upstream.
    public struct TryAllSatisfy<Upstream>: Publisher where Upstream: Publisher {
        public typealias Output = Bool

        public typealias Failure = any Error

        public let upstream: Upstream

        public let predicate: (Upstream.Output) throws -> Bool

        public init(upstream: Upstream, predicate: @escaping (Upstream.Output) throws -> Bool) {
            nashiUnimplemented("Publishers.TryAllSatisfy.init(upstream:predicate:)")
        }

        public func receive<S>(subscriber: S) where S: Subscriber, S.Failure == any Error, S.Input == Bool {
            nashiUnimplemented("Publishers.TryAllSatisfy.receive(subscriber:)")
        }
    }
}

extension Publisher {
    /// Publishes whether a closure returns true for every element.
    public func allSatisfy(_ predicate: @escaping (Self.Output) -> Bool) -> Publishers.AllSatisfy<Self> {
        nashiUnimplemented("Publisher.allSatisfy(_:)")
    }

    /// Publishes whether a closure that can throw returns true for every element.
    public func tryAllSatisfy(_ predicate: @escaping (Self.Output) throws -> Bool) -> Publishers.TryAllSatisfy<Self> {
        nashiUnimplemented("Publisher.tryAllSatisfy(_:)")
    }
}
