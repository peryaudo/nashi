// SPDX-License-Identifier: Apache-2.0

extension Publishers {
    /// A publisher that declares a failure type its upstream, which cannot fail, never sends.
    public struct SetFailureType<Upstream, Failure>: Publisher where Upstream: Publisher, Failure: Error, Upstream.Failure == Never {
        public typealias Output = Upstream.Output

        public let upstream: Upstream

        public init(upstream: Upstream) {
            self.upstream = upstream
        }

        public func receive<S>(subscriber: S) where S: Subscriber, Failure == S.Failure, Upstream.Output == S.Input {
            upstream.subscribe(ForwardingSubscriber<Upstream.Output, Never, S>(name: "SetFailureType", downstream: subscriber, value: { $0 }, failure: { never in switch never {} }))
        }

        public func setFailureType<E>(to failure: E.Type) -> Publishers.SetFailureType<Upstream, E> where E: Error {
            .init(upstream: upstream)
        }
    }
}

extension Publishers.SetFailureType: Equatable where Upstream: Equatable {
    public static func == (lhs: Publishers.SetFailureType<Upstream, Failure>, rhs: Publishers.SetFailureType<Upstream, Failure>) -> Bool {
        lhs.upstream == rhs.upstream
    }
}

extension Publisher where Self.Failure == Never {
    /// Changes the failure type this publisher declares.
    public func setFailureType<E>(to failureType: E.Type) -> Publishers.SetFailureType<Self, E> where E: Error {
        Publishers.SetFailureType(upstream: self)
    }
}
