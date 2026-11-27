// SPDX-License-Identifier: Apache-2.0

import NashiRuntime

extension Publishers {
    /// A publisher that publishes one element in place of an upstream that finishes without an element.
    public struct ReplaceEmpty<Upstream>: Publisher where Upstream: Publisher {
        public typealias Output = Upstream.Output

        public typealias Failure = Upstream.Failure

        public let upstream: Upstream

        public let output: Publishers.ReplaceEmpty<Upstream>.Output

        public init(upstream: Upstream, output: Publishers.ReplaceEmpty<Upstream>.Output) {
            nashiUnimplemented("Publishers.ReplaceEmpty.init(upstream:output:)")
        }

        public func receive<S>(subscriber: S) where S: Subscriber, Upstream.Failure == S.Failure, Upstream.Output == S.Input {
            nashiUnimplemented("Publishers.ReplaceEmpty.receive(subscriber:)")
        }
    }
}

extension Publishers.ReplaceEmpty: Equatable where Upstream: Equatable, Upstream.Output: Equatable {
    public static func == (lhs: Publishers.ReplaceEmpty<Upstream>, rhs: Publishers.ReplaceEmpty<Upstream>) -> Bool {
        nashiUnimplemented("Publishers.ReplaceEmpty.==(_:_:)")
    }
}

extension Publisher {
    /// Publishes an element in place of a stream that finishes without one.
    public func replaceEmpty(with output: Self.Output) -> Publishers.ReplaceEmpty<Self> {
        nashiUnimplemented("Publisher.replaceEmpty(with:)")
    }
}
