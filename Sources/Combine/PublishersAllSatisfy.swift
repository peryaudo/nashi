// SPDX-License-Identifier: Apache-2.0

extension Publishers {
    /// A publisher that publishes whether a closure accepts every element of its upstream.
    public struct AllSatisfy<Upstream>: Publisher where Upstream: Publisher {
        public typealias Output = Bool

        public typealias Failure = Upstream.Failure

        public let upstream: Upstream

        public let predicate: (Upstream.Output) -> Bool

        public init(upstream: Upstream, predicate: @escaping (Upstream.Output) -> Bool) {
            self.upstream = upstream
            self.predicate = predicate
        }

        public func receive<S>(subscriber: S) where S: Subscriber, S.Input == Bool, Upstream.Failure == S.Failure {
            let predicate = self.predicate
            upstream.subscribe(ReducingSubscription<Upstream.Output, Bool, Upstream.Failure, S>(
                name: "AllSatisfy", downstream: subscriber, initial: true, mapFailure: { $0 }
            ) { result, input in
                guard !predicate(input) else { return .proceed }
                result = false
                return .finish
            })
        }
    }

    /// A publisher that publishes whether a closure that can throw accepts every element of its upstream.
    public struct TryAllSatisfy<Upstream>: Publisher where Upstream: Publisher {
        public typealias Output = Bool

        public typealias Failure = any Error

        public let upstream: Upstream

        public let predicate: (Upstream.Output) throws -> Bool

        public init(upstream: Upstream, predicate: @escaping (Upstream.Output) throws -> Bool) {
            self.upstream = upstream
            self.predicate = predicate
        }

        public func receive<S>(subscriber: S) where S: Subscriber, S.Input == Bool, S.Failure == any Error {
            let predicate = self.predicate
            upstream.subscribe(ReducingSubscription<Upstream.Output, Bool, Upstream.Failure, S>(
                name: "TryAllSatisfy", downstream: subscriber, initial: true, mapFailure: { $0 }
            ) { result, input in
                do {
                    guard try !predicate(input) else { return .proceed }
                } catch {
                    return .fail(error)
                }
                result = false
                return .finish
            })
        }
    }
}

extension Publisher {
    /// Publishes whether the closure accepts every element.
    public func allSatisfy(_ predicate: @escaping (Self.Output) -> Bool) -> Publishers.AllSatisfy<Self> {
        Publishers.AllSatisfy(upstream: self, predicate: predicate)
    }

    /// Publishes whether a closure that can throw accepts every element.
    public func tryAllSatisfy(_ predicate: @escaping (Self.Output) throws -> Bool) -> Publishers.TryAllSatisfy<Self> {
        Publishers.TryAllSatisfy(upstream: self, predicate: predicate)
    }
}
