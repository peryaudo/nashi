// SPDX-License-Identifier: Apache-2.0

import NashiRuntime

extension Publishers {
    public final class Multicast<Upstream, SubjectType>: ConnectablePublisher where Upstream: Publisher, SubjectType: Subject, Upstream.Failure == SubjectType.Failure, Upstream.Output == SubjectType.Output {
        public typealias Output = Upstream.Output

        public typealias Failure = Upstream.Failure

        public final let upstream: Upstream

        public final let createSubject: () -> SubjectType

        public init(upstream: Upstream, createSubject: @escaping () -> SubjectType) {
            nashiUnimplemented("Publishers.Multicast.init(upstream:createSubject:)")
        }

        public final func receive<S>(subscriber: S) where S: Subscriber, Upstream.Failure == S.Failure, Upstream.Output == S.Input {
            nashiUnimplemented("Publishers.Multicast.receive(subscriber:)")
        }

        public final func connect() -> any Cancellable {
            nashiUnimplemented("Publishers.Multicast.connect()")
        }
    }
}

extension Publisher {
    public func multicast<S>(_ createSubject: @escaping () -> S) -> Publishers.Multicast<Self, S> where S: Subject, Failure == S.Failure, Output == S.Output {
        nashiUnimplemented("Publisher.multicast(_:)")
    }

    public func multicast<S>(subject: S) -> Publishers.Multicast<Self, S> where S: Subject, Failure == S.Failure, Output == S.Output {
        nashiUnimplemented("Publisher.multicast(subject:)")
    }
}
