// SPDX-License-Identifier: Apache-2.0

extension Publishers {
    /// A publisher that omits the elements of its upstream until a closure returns false.
    public struct DropWhile<Upstream>: Publisher where Upstream: Publisher {
        public typealias Output = Upstream.Output

        public typealias Failure = Upstream.Failure

        public let upstream: Upstream

        public let predicate: (Upstream.Output) -> Bool

        public init(upstream: Upstream, predicate: @escaping (Upstream.Output) -> Bool) {
            self.upstream = upstream
            self.predicate = predicate
        }

        public func receive<S>(subscriber: S) where S: Subscriber, Upstream.Failure == S.Failure, Upstream.Output == S.Input {
            let predicate = self.predicate
            upstream.subscribe(WhileSubscription<Upstream.Output, Upstream.Failure, S>(name: "DropWhile", mode: .drop, downstream: subscriber, failure: { $0 }) { .success(predicate($0)) })
        }
    }

    /// A publisher that omits the elements of its upstream until a closure that can throw returns false.
    public struct TryDropWhile<Upstream>: Publisher where Upstream: Publisher {
        public typealias Output = Upstream.Output

        public typealias Failure = any Error

        public let upstream: Upstream

        public let predicate: (Upstream.Output) throws -> Bool

        public init(upstream: Upstream, predicate: @escaping (Upstream.Output) throws -> Bool) {
            self.upstream = upstream
            self.predicate = predicate
        }

        public func receive<S>(subscriber: S) where S: Subscriber, S.Failure == any Error, Upstream.Output == S.Input {
            let predicate = self.predicate
            upstream.subscribe(WhileSubscription<Upstream.Output, Upstream.Failure, S>(name: "TryDropWhile", mode: .drop, downstream: subscriber, failure: { $0 }) { input in Result { try predicate(input) } })
        }
    }
}

extension Publisher {
    /// Omits elements until a closure returns false and republishes the rest.
    public func drop(while predicate: @escaping (Self.Output) -> Bool) -> Publishers.DropWhile<Self> {
        Publishers.DropWhile(upstream: self, predicate: predicate)
    }

    /// Omits elements until a closure that can throw returns false and republishes the rest.
    public func tryDrop(while predicate: @escaping (Self.Output) throws -> Bool) -> Publishers.TryDropWhile<Self> {
        Publishers.TryDropWhile(upstream: self, predicate: predicate)
    }
}
