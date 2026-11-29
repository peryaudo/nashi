// SPDX-License-Identifier: Apache-2.0

import NashiRuntime

extension Publishers {
    /// A publisher that encodes each element of its upstream with an encoder.
    public struct Encode<Upstream, Coder>: Publisher
    where Upstream: Publisher, Coder: TopLevelEncoder, Upstream.Output: Encodable {
        public typealias Output = Coder.Output
        public typealias Failure = Error

        public let upstream: Upstream

        public init(upstream: Upstream, encoder: Coder) {
            nashiUnimplemented("Publishers.Encode.init(upstream:encoder:)")
        }

        public func receive<S>(subscriber: S)
        where S: Subscriber, Coder.Output == S.Input, S.Failure == any Error {
            nashiUnimplemented("Publishers.Encode.receive(subscriber:)")
        }
    }
}

extension Publisher where Self.Output: Encodable {
    /// Encodes each element of this publisher with an encoder.
    public func encode<Coder>(encoder: Coder) -> Publishers.Encode<Self, Coder> where Coder: TopLevelEncoder {
        nashiUnimplemented("Publisher.encode(encoder:)")
    }
}
