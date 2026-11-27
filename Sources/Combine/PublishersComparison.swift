// SPDX-License-Identifier: Apache-2.0

import NashiRuntime

extension Publishers {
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

extension Publisher {
    public func min(by areInIncreasingOrder: @escaping (Self.Output, Self.Output) -> Bool) -> Publishers.Comparison<Self> {
        nashiUnimplemented("Publisher.min(by:)")
    }

    public func max(by areInIncreasingOrder: @escaping (Self.Output, Self.Output) -> Bool) -> Publishers.Comparison<Self> {
        nashiUnimplemented("Publisher.max(by:)")
    }

    public func tryMin(by areInIncreasingOrder: @escaping (Self.Output, Self.Output) throws -> Bool) -> Publishers.TryComparison<Self> {
        nashiUnimplemented("Publisher.tryMin(by:)")
    }

    public func tryMax(by areInIncreasingOrder: @escaping (Self.Output, Self.Output) throws -> Bool) -> Publishers.TryComparison<Self> {
        nashiUnimplemented("Publisher.tryMax(by:)")
    }
}

extension Publisher where Self.Output: Comparable {
    public func min() -> Publishers.Comparison<Self> {
        nashiUnimplemented("Publisher.min()")
    }
}

extension Publisher where Self.Output: Comparable {
    public func max() -> Publishers.Comparison<Self> {
        nashiUnimplemented("Publisher.max()")
    }
}
