// SPDX-License-Identifier: Apache-2.0

import NashiRuntime

extension Publishers {
    /// A publisher that publishes the number of elements its upstream sent when the upstream finishes.
    public struct Count<Upstream>: Publisher where Upstream: Publisher {
        public typealias Output = Int

        public typealias Failure = Upstream.Failure

        public let upstream: Upstream

        public init(upstream: Upstream) {
            nashiUnimplemented("Publishers.Count.init(upstream:)")
        }

        public func receive<S>(subscriber: S) where S: Subscriber, Upstream.Failure == S.Failure, S.Input == Int {
            nashiUnimplemented("Publishers.Count.receive(subscriber:)")
        }
    }
}

extension Publishers.Count: Equatable where Upstream: Equatable {
    public static func == (lhs: Publishers.Count<Upstream>, rhs: Publishers.Count<Upstream>) -> Bool {
        nashiUnimplemented("Publishers.Count.==(_:_:)")
    }
}

extension Publisher {
    /// Publishes the number of elements when the upstream finishes.
    public func count() -> Publishers.Count<Self> {
        nashiUnimplemented("Publisher.count()")
    }
}
