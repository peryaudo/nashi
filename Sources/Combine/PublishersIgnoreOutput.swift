// SPDX-License-Identifier: Apache-2.0

import NashiRuntime

extension Publishers {
    /// A publisher that drops every element of its upstream and passes on its completion.
    public struct IgnoreOutput<Upstream>: Publisher where Upstream: Publisher {
        public typealias Output = Never

        public typealias Failure = Upstream.Failure

        public let upstream: Upstream

        public init(upstream: Upstream) {
            nashiUnimplemented("Publishers.IgnoreOutput.init(upstream:)")
        }

        public func receive<S>(subscriber: S) where S: Subscriber, Upstream.Failure == S.Failure, S.Input == Never {
            nashiUnimplemented("Publishers.IgnoreOutput.receive(subscriber:)")
        }
    }
}

extension Publishers.IgnoreOutput: Equatable where Upstream: Equatable {
    public static func == (lhs: Publishers.IgnoreOutput<Upstream>, rhs: Publishers.IgnoreOutput<Upstream>) -> Bool {
        nashiUnimplemented("Publishers.IgnoreOutput.==(_:_:)")
    }
}

extension Publisher {
    /// Drops every element and passes on the completion.
    public func ignoreOutput() -> Publishers.IgnoreOutput<Self> {
        nashiUnimplemented("Publisher.ignoreOutput()")
    }
}
