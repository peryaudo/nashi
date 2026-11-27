// SPDX-License-Identifier: Apache-2.0

import NashiRuntime

extension Publishers {
    /// A publisher of the value of a key path of every element of its upstream.
    public struct MapKeyPath<Upstream, Output>: Publisher where Upstream: Publisher {
        public typealias Failure = Upstream.Failure

        public let upstream: Upstream

        public let keyPath: KeyPath<Upstream.Output, Output>

        public func receive<S>(subscriber: S) where S: Subscriber, Output == S.Input, Upstream.Failure == S.Failure {
            nashiUnimplemented("Publishers.MapKeyPath.receive(subscriber:)")
        }
    }

    /// A publisher of the values of two key paths of every element of its upstream, as a tuple.
    public struct MapKeyPath2<Upstream, Output0, Output1>: Publisher where Upstream: Publisher {
        public typealias Output = (Output0, Output1)

        public typealias Failure = Upstream.Failure

        public let upstream: Upstream

        public let keyPath0: KeyPath<Upstream.Output, Output0>

        public let keyPath1: KeyPath<Upstream.Output, Output1>

        public func receive<S>(subscriber: S) where S: Subscriber, Upstream.Failure == S.Failure, S.Input == (Output0, Output1) {
            nashiUnimplemented("Publishers.MapKeyPath2.receive(subscriber:)")
        }
    }

    /// A publisher of the values of three key paths of every element of its upstream, as a tuple.
    public struct MapKeyPath3<Upstream, Output0, Output1, Output2>: Publisher where Upstream: Publisher {
        public typealias Output = (Output0, Output1, Output2)

        public typealias Failure = Upstream.Failure

        public let upstream: Upstream

        public let keyPath0: KeyPath<Upstream.Output, Output0>

        public let keyPath1: KeyPath<Upstream.Output, Output1>

        public let keyPath2: KeyPath<Upstream.Output, Output2>

        public func receive<S>(subscriber: S) where S: Subscriber, Upstream.Failure == S.Failure, S.Input == (Output0, Output1, Output2) {
            nashiUnimplemented("Publishers.MapKeyPath3.receive(subscriber:)")
        }
    }
}

extension Publisher {
    /// Publishes the value of a key path of every element.
    public func map<T>(_ keyPath: KeyPath<Self.Output, T>) -> Publishers.MapKeyPath<Self, T> {
        nashiUnimplemented("Publisher.map(_:)")
    }

    /// Publishes the values of two key paths of every element as a tuple.
    public func map<T0, T1>(_ keyPath0: KeyPath<Self.Output, T0>, _ keyPath1: KeyPath<Self.Output, T1>) -> Publishers.MapKeyPath2<Self, T0, T1> {
        nashiUnimplemented("Publisher.map(_:_:)")
    }

    /// Publishes the values of three key paths of every element as a tuple.
    public func map<T0, T1, T2>(_ keyPath0: KeyPath<Self.Output, T0>, _ keyPath1: KeyPath<Self.Output, T1>, _ keyPath2: KeyPath<Self.Output, T2>) -> Publishers.MapKeyPath3<Self, T0, T1, T2> {
        nashiUnimplemented("Publisher.map(_:_:_:)")
    }
}
