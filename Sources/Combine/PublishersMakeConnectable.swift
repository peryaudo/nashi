// SPDX-License-Identifier: Apache-2.0

import NashiRuntime

extension Publishers {
    public struct MakeConnectable<Upstream>: ConnectablePublisher where Upstream: Publisher {
        public typealias Output = Upstream.Output

        public typealias Failure = Upstream.Failure

        public init(upstream: Upstream) {
            nashiUnimplemented("Publishers.MakeConnectable.init(upstream:)")
        }

        public func receive<S>(subscriber: S) where S: Subscriber, Upstream.Failure == S.Failure, Upstream.Output == S.Input {
            nashiUnimplemented("Publishers.MakeConnectable.receive(subscriber:)")
        }

        public func connect() -> any Cancellable {
            nashiUnimplemented("Publishers.MakeConnectable.connect()")
        }
    }
}

extension Publisher where Failure == Never {
    public func makeConnectable() -> Publishers.MakeConnectable<Self> {
        nashiUnimplemented("Publisher.makeConnectable()")
    }
}
