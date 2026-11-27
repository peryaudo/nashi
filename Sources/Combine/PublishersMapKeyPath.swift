// SPDX-License-Identifier: Apache-2.0

extension Publishers {
    /// A publisher of the value of a key path of every element of its upstream.
    public struct MapKeyPath<Upstream, Output>: Publisher where Upstream: Publisher {
        public typealias Failure = Upstream.Failure

        public let upstream: Upstream

        public let keyPath: KeyPath<Upstream.Output, Output>

        public func receive<S>(subscriber: S) where S: Subscriber, Output == S.Input, Upstream.Failure == S.Failure {
            let keyPath = self.keyPath
            upstream.subscribe(ForwardingSubscriber<Upstream.Output, Upstream.Failure, S>(name: "ValueForKey", downstream: subscriber, children: [("keyPath", keyPath)], value: { $0[keyPath: keyPath] }, failure: { $0 }))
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
            let keyPath0 = self.keyPath0
            let keyPath1 = self.keyPath1
            upstream.subscribe(ForwardingSubscriber<Upstream.Output, Upstream.Failure, S>(name: "ValueForKeys", downstream: subscriber, children: [("keyPath0", keyPath0), ("keyPath1", keyPath1)], value: { ($0[keyPath: keyPath0], $0[keyPath: keyPath1]) }, failure: { $0 }))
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
            let keyPath0 = self.keyPath0
            let keyPath1 = self.keyPath1
            let keyPath2 = self.keyPath2
            upstream.subscribe(ForwardingSubscriber<Upstream.Output, Upstream.Failure, S>(name: "ValueForKeys", downstream: subscriber, children: [("keyPath0", keyPath0), ("keyPath1", keyPath1), ("keyPath2", keyPath2)], value: { ($0[keyPath: keyPath0], $0[keyPath: keyPath1], $0[keyPath: keyPath2]) }, failure: { $0 }))
        }
    }
}

extension Publisher {
    /// Publishes the value of a key path of every element.
    public func map<T>(_ keyPath: KeyPath<Self.Output, T>) -> Publishers.MapKeyPath<Self, T> {
        Publishers.MapKeyPath(upstream: self, keyPath: keyPath)
    }

    /// Publishes the values of two key paths of every element as a tuple.
    public func map<T0, T1>(_ keyPath0: KeyPath<Self.Output, T0>, _ keyPath1: KeyPath<Self.Output, T1>) -> Publishers.MapKeyPath2<Self, T0, T1> {
        Publishers.MapKeyPath2(upstream: self, keyPath0: keyPath0, keyPath1: keyPath1)
    }

    /// Publishes the values of three key paths of every element as a tuple.
    public func map<T0, T1, T2>(_ keyPath0: KeyPath<Self.Output, T0>, _ keyPath1: KeyPath<Self.Output, T1>, _ keyPath2: KeyPath<Self.Output, T2>) -> Publishers.MapKeyPath3<Self, T0, T1, T2> {
        Publishers.MapKeyPath3(upstream: self, keyPath0: keyPath0, keyPath1: keyPath1, keyPath2: keyPath2)
    }
}
