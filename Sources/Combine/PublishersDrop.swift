// SPDX-License-Identifier: Apache-2.0

import NashiRuntime

extension Publishers {
    /// A publisher that omits a number of elements and republishes the ones after them.
    public struct Drop<Upstream>: Publisher where Upstream: Publisher {
        public typealias Output = Upstream.Output

        public typealias Failure = Upstream.Failure

        public let upstream: Upstream

        public let count: Int

        public init(upstream: Upstream, count: Int) {
            nashiUnimplemented("Publishers.Drop.init(upstream:count:)")
        }

        public func receive<S>(subscriber: S) where S: Subscriber, Upstream.Failure == S.Failure, Upstream.Output == S.Input {
            nashiUnimplemented("Publishers.Drop.receive(subscriber:)")
        }
    }
}

extension Publishers.Drop: Equatable where Upstream: Equatable {
    public static func == (lhs: Publishers.Drop<Upstream>, rhs: Publishers.Drop<Upstream>) -> Bool {
        nashiUnimplemented("Publishers.Drop.==(_:_:)")
    }
}

extension Publisher {
    /// Omits the given number of elements and republishes the ones after them.
    public func dropFirst(_ count: Int = 1) -> Publishers.Drop<Self> {
        nashiUnimplemented("Publisher.dropFirst(_:)")
    }
}
