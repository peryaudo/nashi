// SPDX-License-Identifier: Apache-2.0

import NashiRuntime

extension Publishers {
    /// A publisher that publishes one element of its upstream, chosen by an ordering closure, when the upstream finishes.
    public struct Comparison<Upstream>: Publisher where Upstream: Publisher {
        public typealias Output = Upstream.Output

        public typealias Failure = Upstream.Failure

        public let upstream: Upstream

        public let areInIncreasingOrder: (Upstream.Output, Upstream.Output) -> Bool

        public init(upstream: Upstream, areInIncreasingOrder: @escaping (Upstream.Output, Upstream.Output) -> Bool) {
            nashiUnimplemented("Publishers.Comparison.init(upstream:areInIncreasingOrder:)")
        }

        public func receive<S>(subscriber: S) where S: Subscriber, Upstream.Failure == S.Failure, Upstream.Output == S.Input {
            nashiUnimplemented("Publishers.Comparison.receive(subscriber:)")
        }
    }

    /// A publisher that publishes one element of its upstream, chosen by an ordering closure that can throw, when the upstream finishes.
    public struct TryComparison<Upstream>: Publisher where Upstream: Publisher {
        public typealias Output = Upstream.Output

        public typealias Failure = any Error

        public let upstream: Upstream

        public let areInIncreasingOrder: (Upstream.Output, Upstream.Output) throws -> Bool

        public init(upstream: Upstream, areInIncreasingOrder: @escaping (Upstream.Output, Upstream.Output) throws -> Bool) {
            nashiUnimplemented("Publishers.TryComparison.init(upstream:areInIncreasingOrder:)")
        }

        public func receive<S>(subscriber: S) where S: Subscriber, Upstream.Output == S.Input, S.Failure == any Error {
            nashiUnimplemented("Publishers.TryComparison.receive(subscriber:)")
        }
    }
}

extension Publisher where Self.Output: Comparable {
    /// Publishes the least element when the upstream finishes.
    public func min() -> Publishers.Comparison<Self> {
        nashiUnimplemented("Publisher.min()")
    }

    /// Publishes the greatest element when the upstream finishes.
    public func max() -> Publishers.Comparison<Self> {
        nashiUnimplemented("Publisher.max()")
    }
}

extension Publisher {
    /// Publishes the least element by an ordering closure when the upstream finishes.
    public func min(by areInIncreasingOrder: @escaping (Self.Output, Self.Output) -> Bool) -> Publishers.Comparison<Self> {
        nashiUnimplemented("Publisher.min(by:)")
    }

    /// Publishes the greatest element by an ordering closure when the upstream finishes.
    public func max(by areInIncreasingOrder: @escaping (Self.Output, Self.Output) -> Bool) -> Publishers.Comparison<Self> {
        nashiUnimplemented("Publisher.max(by:)")
    }

    /// Publishes the least element by an ordering closure that can throw when the upstream finishes.
    public func tryMin(by areInIncreasingOrder: @escaping (Self.Output, Self.Output) throws -> Bool) -> Publishers.TryComparison<Self> {
        nashiUnimplemented("Publisher.tryMin(by:)")
    }

    /// Publishes the greatest element by an ordering closure that can throw when the upstream finishes.
    public func tryMax(by areInIncreasingOrder: @escaping (Self.Output, Self.Output) throws -> Bool) -> Publishers.TryComparison<Self> {
        nashiUnimplemented("Publisher.tryMax(by:)")
    }
}
