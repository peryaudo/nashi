// SPDX-License-Identifier: Apache-2.0

import NashiRuntime

extension Publishers {
    public final class Share<Upstream>: Publisher, Equatable where Upstream: Publisher {
        public typealias Output = Upstream.Output

        public typealias Failure = Upstream.Failure

        public final let upstream: Upstream

        public init(upstream: Upstream) {
            nashiUnimplemented("Publishers.Share.init(upstream:)")
        }

        public final func receive<S>(subscriber: S) where S: Subscriber, Upstream.Failure == S.Failure, Upstream.Output == S.Input {
            nashiUnimplemented("Publishers.Share.receive(subscriber:)")
        }

        public static func == (lhs: Publishers.Share<Upstream>, rhs: Publishers.Share<Upstream>) -> Bool {
            nashiUnimplemented("Publishers.Share.==(_:_:)")
        }
    }
}

extension Publisher {
    public func share() -> Publishers.Share<Self> {
        nashiUnimplemented("Publisher.share()")
    }
}
