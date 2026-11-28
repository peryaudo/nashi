// SPDX-License-Identifier: Apache-2.0

import NashiRuntime

extension Publishers {
    /// A publisher that republishes the elements of the publisher its upstream sent most recently.
    public struct SwitchToLatest<P, Upstream>: Publisher where P: Publisher, P == Upstream.Output, Upstream: Publisher, P.Failure == Upstream.Failure {
        public typealias Output = P.Output

        public typealias Failure = P.Failure

        public let upstream: Upstream

        public init(upstream: Upstream) {
            nashiUnimplemented("Publishers.SwitchToLatest.init(upstream:)")
        }

        public func receive<S>(subscriber: S) where S: Subscriber, P.Output == S.Input, Upstream.Failure == S.Failure {
            nashiUnimplemented("Publishers.SwitchToLatest.receive(subscriber:)")
        }
    }
}

extension Publisher where Failure == Output.Failure, Output: Publisher {
    /// Republishes the elements of the publisher this publisher sent most recently.
    public func switchToLatest() -> Publishers.SwitchToLatest<Self.Output, Self> {
        nashiUnimplemented("Publisher.switchToLatest()")
    }
}

extension Publisher where Failure == Never, Output: Publisher {
    /// Republishes the elements of the publisher this publisher, which never fails, sent most recently.
    public func switchToLatest() -> Publishers.SwitchToLatest<Self.Output, Publishers.SetFailureType<Self, Self.Output.Failure>> {
        nashiUnimplemented("Publisher.switchToLatest()")
    }
}

extension Publisher where Output: Publisher, Output.Failure == Never {
    /// Republishes the elements of the publisher, one that never fails, this publisher sent most recently.
    public func switchToLatest() -> Publishers.SwitchToLatest<Publishers.SetFailureType<Self.Output, Self.Failure>, Publishers.Map<Self, Publishers.SetFailureType<Self.Output, Self.Failure>>> {
        nashiUnimplemented("Publisher.switchToLatest()")
    }
}

extension Publisher where Failure == Never, Output: Publisher, Output.Failure == Never {
    /// Republishes the elements of the publisher this publisher sent most recently, where neither fails.
    public func switchToLatest() -> Publishers.SwitchToLatest<Self.Output, Self> {
        nashiUnimplemented("Publisher.switchToLatest()")
    }
}
