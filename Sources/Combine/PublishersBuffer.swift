// SPDX-License-Identifier: Apache-2.0

import NashiRuntime

extension Publishers {
    /// How a buffer asks its upstream for elements.
    public enum PrefetchStrategy: Equatable, Hashable {
        case byRequest
        case keepFull
    }

    /// What a buffer does with an element that arrives when it is full.
    public enum BufferingStrategy<Failure> where Failure: Error {
        case dropNewest
        case dropOldest
        case customError(() -> Failure)
    }

    /// A publisher that stores elements of its upstream until the subscriber asks for them.
    public struct Buffer<Upstream>: Publisher where Upstream: Publisher {
        public typealias Output = Upstream.Output
        public typealias Failure = Upstream.Failure

        public let upstream: Upstream

        public let size: Int

        public let prefetch: Publishers.PrefetchStrategy

        public let whenFull: Publishers.BufferingStrategy<Publishers.Buffer<Upstream>.Failure>

        public init(
            upstream: Upstream,
            size: Int,
            prefetch: Publishers.PrefetchStrategy,
            whenFull: Publishers.BufferingStrategy<Publishers.Buffer<Upstream>.Failure>
        ) {
            nashiUnimplemented("Publishers.Buffer.init(upstream:size:prefetch:whenFull:)")
        }

        public func receive<S>(subscriber: S)
        where S: Subscriber, Upstream.Failure == S.Failure, Upstream.Output == S.Input {
            nashiUnimplemented("Publishers.Buffer.receive(subscriber:)")
        }
    }
}

extension Publisher {
    /// Stores elements of this publisher until the subscriber asks for them.
    public func buffer(
        size: Int,
        prefetch: Publishers.PrefetchStrategy,
        whenFull: Publishers.BufferingStrategy<Self.Failure>
    ) -> Publishers.Buffer<Self> {
        nashiUnimplemented("Publisher.buffer(size:prefetch:whenFull:)")
    }
}
