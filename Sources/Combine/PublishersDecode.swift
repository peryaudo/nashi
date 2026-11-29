// SPDX-License-Identifier: Apache-2.0

extension Publishers {
    /// A publisher that decodes each element of its upstream with a decoder.
    public struct Decode<Upstream, Output, Coder>: Publisher
    where Upstream: Publisher, Output: Decodable, Coder: TopLevelDecoder, Upstream.Output == Coder.Input {
        public typealias Failure = Error

        public let upstream: Upstream

        private let decoder: Coder

        public init(upstream: Upstream, decoder: Coder) {
            self.upstream = upstream
            self.decoder = decoder
        }

        public func receive<S>(subscriber: S)
        where S: Subscriber, Output == S.Input, S.Failure == any Error {
            let decoder = self.decoder
            upstream.subscribe(CodingSubscription<Upstream.Output, Upstream.Failure, S>(name: "Decode", downstream: subscriber) { input in
                try decoder.decode(Output.self, from: input)
            })
        }
    }
}

extension Publisher {
    /// Decodes each element of this publisher with a decoder.
    public func decode<Item, Coder>(type: Item.Type, decoder: Coder) -> Publishers.Decode<Self, Item, Coder>
    where Item: Decodable, Coder: TopLevelDecoder, Self.Output == Coder.Input {
        Publishers.Decode(upstream: self, decoder: decoder)
    }
}
