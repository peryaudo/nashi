// SPDX-License-Identifier: Apache-2.0

extension Publishers {
    /// A publisher that republishes the elements of its upstream while a closure returns true.
    public struct PrefixWhile<Upstream>: Publisher where Upstream: Publisher {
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
            upstream.subscribe(WhileSubscription<Upstream.Output, Upstream.Failure, S>(name: "PrefixWhile", mode: .prefix, downstream: subscriber, failure: { $0 }) { .success(predicate($0)) })
        }
    }

    /// A publisher that republishes the elements of its upstream while a closure that can throw returns true.
    public struct TryPrefixWhile<Upstream>: Publisher where Upstream: Publisher {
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
            upstream.subscribe(WhileSubscription<Upstream.Output, Upstream.Failure, S>(name: "TryPrefixWhile", mode: .prefix, downstream: subscriber, failure: { $0 }) { input in Result { try predicate(input) } })
        }
    }
}

extension Publisher {
    /// Republishes elements while a closure returns true.
    public func prefix(while predicate: @escaping (Self.Output) -> Bool) -> Publishers.PrefixWhile<Self> {
        Publishers.PrefixWhile(upstream: self, predicate: predicate)
    }

    /// Republishes elements while a closure that can throw returns true.
    public func tryPrefix(while predicate: @escaping (Self.Output) throws -> Bool) -> Publishers.TryPrefixWhile<Self> {
        Publishers.TryPrefixWhile(upstream: self, predicate: predicate)
    }
}
