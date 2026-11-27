// SPDX-License-Identifier: Apache-2.0

import NashiRuntime

extension Publishers {
    /// A publisher that publishes one element and finishes in place of a failure of its upstream.
    public struct ReplaceError<Upstream>: Publisher where Upstream: Publisher {
        public typealias Output = Upstream.Output

        public typealias Failure = Never

        public let upstream: Upstream

        public let output: Publishers.ReplaceError<Upstream>.Output

        public init(upstream: Upstream, output: Publishers.ReplaceError<Upstream>.Output) {
            nashiUnimplemented("Publishers.ReplaceError.init(upstream:output:)")
        }

        public func receive<S>(subscriber: S) where S: Subscriber, Upstream.Output == S.Input, S.Failure == Never {
            nashiUnimplemented("Publishers.ReplaceError.receive(subscriber:)")
        }
    }
}

extension Publishers.ReplaceError: Equatable where Upstream: Equatable, Upstream.Output: Equatable {
    public static func == (lhs: Publishers.ReplaceError<Upstream>, rhs: Publishers.ReplaceError<Upstream>) -> Bool {
        nashiUnimplemented("Publishers.ReplaceError.==(_:_:)")
    }
}

extension Publisher {
    /// Publishes an element and finishes in place of a failure.
    public func replaceError(with output: Self.Output) -> Publishers.ReplaceError<Self> {
        nashiUnimplemented("Publisher.replaceError(with:)")
    }
}
