// SPDX-License-Identifier: Apache-2.0

import NashiRuntime

extension Publishers {
    /// A publisher that turns each element of its upstream into a publisher and republishes the elements of those publishers.
    public struct FlatMap<NewPublisher, Upstream>: Publisher where NewPublisher: Publisher, Upstream: Publisher, NewPublisher.Failure == Upstream.Failure {
        public typealias Output = NewPublisher.Output

        public typealias Failure = Upstream.Failure

        public let upstream: Upstream

        public let maxPublishers: Subscribers.Demand

        public let transform: (Upstream.Output) -> NewPublisher

        public init(upstream: Upstream, maxPublishers: Subscribers.Demand, transform: @escaping (Upstream.Output) -> NewPublisher) {
            nashiUnimplemented("Publishers.FlatMap.init(upstream:maxPublishers:transform:)")
        }

        public func receive<S>(subscriber: S) where S: Subscriber, NewPublisher.Output == S.Input, Upstream.Failure == S.Failure {
            nashiUnimplemented("Publishers.FlatMap.receive(subscriber:)")
        }
    }
}

extension Publisher {
    /// Turns each element into a publisher of the same failure and republishes the elements of at most `maxPublishers` of them at a time.
    public func flatMap<T, P>(maxPublishers: Subscribers.Demand = .unlimited, _ transform: @escaping (Self.Output) -> P) -> Publishers.FlatMap<P, Self> where T == P.Output, P: Publisher, Self.Failure == P.Failure {
        nashiUnimplemented("Publisher.flatMap(maxPublishers:_:)")
    }

    /// Turns each element into a publisher that never fails and republishes the elements of at most `maxPublishers` of them at a time.
    public func flatMap<P>(maxPublishers: Subscribers.Demand = .unlimited, _ transform: @escaping (Self.Output) -> P) -> Publishers.FlatMap<Publishers.SetFailureType<P, Self.Failure>, Self> where P: Publisher, P.Failure == Never {
        nashiUnimplemented("Publisher.flatMap(maxPublishers:_:)")
    }
}

extension Publisher where Failure == Never {
    /// Turns each element of a publisher that never fails into a publisher that may fail and republishes the elements of at most `maxPublishers` of them at a time.
    public func flatMap<P>(maxPublishers: Subscribers.Demand = .unlimited, _ transform: @escaping (Self.Output) -> P) -> Publishers.FlatMap<P, Publishers.SetFailureType<Self, P.Failure>> where P: Publisher {
        nashiUnimplemented("Publisher.flatMap(maxPublishers:_:)")
    }

    /// Turns each element of a publisher that never fails into a publisher that never fails and republishes the elements of at most `maxPublishers` of them at a time.
    public func flatMap<P>(maxPublishers: Subscribers.Demand = .unlimited, _ transform: @escaping (Self.Output) -> P) -> Publishers.FlatMap<P, Self> where P: Publisher, P.Failure == Never {
        nashiUnimplemented("Publisher.flatMap(maxPublishers:_:)")
    }
}
