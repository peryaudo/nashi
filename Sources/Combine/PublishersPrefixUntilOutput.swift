// SPDX-License-Identifier: Apache-2.0

import NashiRuntime

extension Publishers {
    /// A publisher that republishes the elements of its upstream until a second publisher produces an element.
    public struct PrefixUntilOutput<Upstream, Other>: Publisher where Upstream: Publisher, Other: Publisher {
        public typealias Output = Upstream.Output

        public typealias Failure = Upstream.Failure

        public let upstream: Upstream

        public let other: Other

        public init(upstream: Upstream, other: Other) {
            nashiUnimplemented("Publishers.PrefixUntilOutput.init(upstream:other:)")
        }

        public func receive<S>(subscriber: S) where S: Subscriber, Upstream.Failure == S.Failure, Upstream.Output == S.Input {
            nashiUnimplemented("Publishers.PrefixUntilOutput.receive(subscriber:)")
        }
    }
}

extension Publisher {
    /// Republishes the elements of the upstream until the given publisher produces an element.
    public func prefix<P>(untilOutputFrom publisher: P) -> Publishers.PrefixUntilOutput<Self, P> where P: Publisher {
        nashiUnimplemented("Publisher.prefix(untilOutputFrom:)")
    }
}
