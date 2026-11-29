// SPDX-License-Identifier: Apache-2.0

import NashiRuntime

extension Publishers {
    public class Autoconnect<Upstream>: Publisher where Upstream: ConnectablePublisher {
        public typealias Output = Upstream.Output

        public typealias Failure = Upstream.Failure

        public final let upstream: Upstream

        public init(upstream: Upstream) {
            nashiUnimplemented("Publishers.Autoconnect.init(upstream:)")
        }

        public func receive<S>(subscriber: S) where S: Subscriber, Upstream.Failure == S.Failure, Upstream.Output == S.Input {
            nashiUnimplemented("Publishers.Autoconnect.receive(subscriber:)")
        }
    }
}

extension ConnectablePublisher {
    public func autoconnect() -> Publishers.Autoconnect<Self> {
        nashiUnimplemented("ConnectablePublisher.autoconnect()")
    }
}
