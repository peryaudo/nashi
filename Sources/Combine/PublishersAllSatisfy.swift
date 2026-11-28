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
            let fold = ReducingFold<Upstream.Output, Bool, S.Failure>.closure { satisfied, input in
                predicate(input) ? (satisfied, false) : (false, true)
            }
            upstream.subscribe(ReducingSubscription(name: "AllSatisfy", downstream: subscriber, initial: true, fold: fold, result: { $0 }, failure: { $0 }))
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
            let fold = ReducingFold<Upstream.Output, Bool, any Error>.closure { (satisfied: Bool?, input: Upstream.Output) throws(any Error) in
                try predicate(input) ? (satisfied, false) : (false, true)
            }
            upstream.subscribe(ReducingSubscription<Upstream.Output, Upstream.Failure, Bool, S>(name: "TryAllSatisfy", downstream: subscriber, initial: true, fold: fold, result: { $0 }, failure: { $0 }))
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
