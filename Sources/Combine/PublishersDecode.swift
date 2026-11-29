// SPDX-License-Identifier: Apache-2.0

import NashiRuntime

extension Publishers {
    /// A publisher that decodes each element of its upstream with a decoder.
    public struct Decode<Upstream, Output, Coder>: Publisher
    where Upstream: Publisher, Output: Decodable, Coder: TopLevelDecoder, Upstream.Output == Coder.Input {
        public typealias Failure = Error

        public let upstream: Upstream

        public init(upstream: Upstream, decoder: Coder) {
            nashiUnimplemented("Publishers.Decode.init(upstream:decoder:)")
        }

        public func receive<S>(subscriber: S)
        where S: Subscriber, Output == S.Input, S.Failure == any Error {
            nashiUnimplemented("Publishers.Decode.receive(subscriber:)")
        }
    }
}

extension Publisher {
    /// Decodes each element of this publisher with a decoder.
    public func decode<Item, Coder>(type: Item.Type, decoder: Coder) -> Publishers.Decode<Self, Item, Coder>
    where Item: Decodable, Coder: TopLevelDecoder, Self.Output == Coder.Input {
        nashiUnimplemented("Publisher.decode(type:decoder:)")
    }
}
