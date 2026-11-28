// SPDX-License-Identifier: Apache-2.0

import NashiRuntime

extension Publishers {
    /// A publisher that subscribes to its upstream again when the upstream fails.
    public struct Retry<Upstream>: Publisher where Upstream: Publisher {
        public typealias Output = Upstream.Output

        public typealias Failure = Upstream.Failure

        public let upstream: Upstream

        public let retries: Int?

        public init(upstream: Upstream, retries: Int?) {
            nashiUnimplemented("Publishers.Retry.init(upstream:retries:)")
        }

        public func receive<S>(subscriber: S) where S: Subscriber, Upstream.Failure == S.Failure, Upstream.Output == S.Input {
            nashiUnimplemented("Publishers.Retry.receive(subscriber:)")
        }
    }
}

extension Publishers.Retry: Equatable where Upstream: Equatable {
    public static func == (lhs: Publishers.Retry<Upstream>, rhs: Publishers.Retry<Upstream>) -> Bool {
        nashiUnimplemented("Publishers.Retry.==(_:_:)")
    }
}

extension Publisher {
    /// Subscribes to this publisher again when it fails, at most `retries` times.
    public func retry(_ retries: Int) -> Publishers.Retry<Self> {
        nashiUnimplemented("Publisher.retry(_:)")
    }
}
