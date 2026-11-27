// SPDX-License-Identifier: Apache-2.0

import NashiRuntime

extension Publishers {
    /// A publisher that declares a failure type its upstream, which cannot fail, never sends.
    public struct SetFailureType<Upstream, Failure>: Publisher where Upstream: Publisher, Failure: Error, Upstream.Failure == Never {
        public typealias Output = Upstream.Output

        public let upstream: Upstream

        public init(upstream: Upstream) {
            nashiUnimplemented("Publishers.SetFailureType.init(upstream:)")
        }

        public func receive<S>(subscriber: S) where S: Subscriber, Failure == S.Failure, Upstream.Output == S.Input {
            nashiUnimplemented("Publishers.SetFailureType.receive(subscriber:)")
        }

        public func setFailureType<E>(to failure: E.Type) -> Publishers.SetFailureType<Upstream, E> where E: Error {
            nashiUnimplemented("Publishers.SetFailureType.setFailureType(to:)")
        }
    }
}

extension Publishers.SetFailureType: Equatable where Upstream: Equatable {
    public static func == (lhs: Publishers.SetFailureType<Upstream, Failure>, rhs: Publishers.SetFailureType<Upstream, Failure>) -> Bool {
        nashiUnimplemented("Publishers.SetFailureType.==(_:_:)")
    }
}

extension Publisher where Self.Failure == Never {
    /// Changes the failure type this publisher declares.
    public func setFailureType<E>(to failureType: E.Type) -> Publishers.SetFailureType<Self, E> where E: Error {
        nashiUnimplemented("Publisher.setFailureType(to:)")
    }
}
