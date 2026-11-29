// SPDX-License-Identifier: Apache-2.0

extension Publishers {
    /// A connectable publisher over an upstream that cannot fail: a multicast publisher whose
    /// subject is a `PassthroughSubject` of its own, shared by every copy of the structure.
    public struct MakeConnectable<Upstream>: ConnectablePublisher where Upstream: Publisher {
        public typealias Output = Upstream.Output

        public typealias Failure = Upstream.Failure

        private let multicast: Multicast<Upstream, PassthroughSubject<Upstream.Output, Upstream.Failure>>

        public init(upstream: Upstream) {
            multicast = Multicast(upstream: upstream, createSubject: { PassthroughSubject() })
        }

        public func receive<S>(subscriber: S) where S: Subscriber, Upstream.Failure == S.Failure, Upstream.Output == S.Input {
            multicast.receive(subscriber: subscriber)
        }

        public func connect() -> any Cancellable {
            multicast.connect()
        }
    }
}

extension Publisher where Failure == Never {
    /// Wraps the publisher so that it publishes only after `connect()`.
    public func makeConnectable() -> Publishers.MakeConnectable<Self> {
        Publishers.MakeConnectable(upstream: self)
    }
}
