// SPDX-License-Identifier: Apache-2.0

extension Publishers {
    /// A publisher that publishes whether a closure returns true for every element of its upstream.
    public struct AllSatisfy<Upstream>: Publisher where Upstream: Publisher {
        public typealias Output = Bool

        public typealias Failure = Upstream.Failure

        public let upstream: Upstream

        public let predicate: (Upstream.Output) -> Bool

        public init(upstream: Upstream, predicate: @escaping (Upstream.Output) -> Bool) {
            self.upstream = upstream
            self.predicate = predicate
        }

        public func receive<S>(subscriber: S) where S: Subscriber, Upstream.Failure == S.Failure, S.Input == Bool {
            let predicate = self.predicate
            upstream.subscribe(ReduceProducer<Upstream.Output, Upstream.Failure, S>(name: "AllSatisfy", downstream: subscriber, initial: true, convertFailure: { $0 }) { result, input in
                guard !predicate(input) else { return .continue }
                result = false
                return .finish
            })
        }
    }

    /// A publisher that publishes whether a closure that can throw returns true for every element of its upstream.
    public struct TryAllSatisfy<Upstream>: Publisher where Upstream: Publisher {
        public typealias Output = Bool

        public typealias Failure = any Error

        public let upstream: Upstream

        public let predicate: (Upstream.Output) throws -> Bool

        public init(upstream: Upstream, predicate: @escaping (Upstream.Output) throws -> Bool) {
            self.upstream = upstream
            self.predicate = predicate
        }

        public func receive<S>(subscriber: S) where S: Subscriber, S.Failure == any Error, S.Input == Bool {
            let predicate = self.predicate
            upstream.subscribe(ReduceProducer<Upstream.Output, Upstream.Failure, S>(name: "TryAllSatisfy", downstream: subscriber, initial: true, convertFailure: { $0 }) { result, input in
                do {
                    guard try !predicate(input) else { return .continue }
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
    /// Publishes whether a closure returns true for every element.
    public func allSatisfy(_ predicate: @escaping (Self.Output) -> Bool) -> Publishers.AllSatisfy<Self> {
        Publishers.AllSatisfy(upstream: self, predicate: predicate)
    }

    /// Publishes whether a closure that can throw returns true for every element.
    public func tryAllSatisfy(_ predicate: @escaping (Self.Output) throws -> Bool) -> Publishers.TryAllSatisfy<Self> {
        Publishers.TryAllSatisfy(upstream: self, predicate: predicate)
    }
}
