// SPDX-License-Identifier: Apache-2.0

import NashiRuntime

extension Publishers {
    /// A publisher that gathers the elements of its upstream into one array.
    public struct Collect<Upstream>: Publisher where Upstream: Publisher {
        public typealias Output = [Upstream.Output]

        public typealias Failure = Upstream.Failure

        public let upstream: Upstream

        public init(upstream: Upstream) {
            nashiUnimplemented("Publishers.Collect.init(upstream:)")
        }

        public func receive<S>(subscriber: S) where S: Subscriber, S.Input == [Upstream.Output], Upstream.Failure == S.Failure {
            nashiUnimplemented("Publishers.Collect.receive(subscriber:)")
        }
    }

    /// A publisher that gathers the elements of its upstream into arrays of at most a given length.
    public struct CollectByCount<Upstream>: Publisher where Upstream: Publisher {
        public typealias Output = [Upstream.Output]

        public typealias Failure = Upstream.Failure

        public let upstream: Upstream

        public let count: Int

        public init(upstream: Upstream, count: Int) {
            nashiUnimplemented("Publishers.CollectByCount.init(upstream:count:)")
        }

        public func receive<S>(subscriber: S) where S: Subscriber, S.Input == [Upstream.Output], Upstream.Failure == S.Failure {
            nashiUnimplemented("Publishers.CollectByCount.receive(subscriber:)")
        }
    }
}

extension Publishers.Collect: Equatable where Upstream: Equatable {
    public static func == (lhs: Publishers.Collect<Upstream>, rhs: Publishers.Collect<Upstream>) -> Bool {
        nashiUnimplemented("Publishers.Collect.==(_:_:)")
    }
}

extension Publishers.CollectByCount: Equatable where Upstream: Equatable {
    public static func == (lhs: Publishers.CollectByCount<Upstream>, rhs: Publishers.CollectByCount<Upstream>) -> Bool {
        nashiUnimplemented("Publishers.CollectByCount.==(_:_:)")
    }
}

extension Publisher {
    /// Gathers every element into one array, published when the upstream finishes.
    public func collect() -> Publishers.Collect<Self> {
        nashiUnimplemented("Publisher.collect()")
    }

    /// Gathers the elements into arrays of at most the given length.
    public func collect(_ count: Int) -> Publishers.CollectByCount<Self> {
        nashiUnimplemented("Publisher.collect(_:)")
    }
}
