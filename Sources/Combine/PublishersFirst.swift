// SPDX-License-Identifier: Apache-2.0

extension Publishers {
    /// A publisher that republishes the first element of its upstream and then finishes.
    public struct First<Upstream>: Publisher where Upstream: Publisher {
        public typealias Output = Upstream.Output

        public typealias Failure = Upstream.Failure

        public let upstream: Upstream

        public init(upstream: Upstream) {
            self.upstream = upstream
        }

        public func receive<S>(subscriber: S) where S: Subscriber, Upstream.Failure == S.Failure, Upstream.Output == S.Input {
            let fold = ReducingFold<Upstream.Output, Upstream.Output, S.Failure>.closure { _, input in
                (input, true)
            }
            upstream.subscribe(ReducingSubscription(name: "First", downstream: subscriber, initial: nil, fold: fold, result: { $0 }, failure: { $0 }))
        }
    }

    /// A publisher that republishes the first element of its upstream for which a closure returns true.
    public struct FirstWhere<Upstream>: Publisher where Upstream: Publisher {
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
            let fold = ReducingFold<Upstream.Output, Upstream.Output, S.Failure>.closure { current, input in
                predicate(input) ? (input, true) : (current, false)
            }
            upstream.subscribe(ReducingSubscription(name: "TryFirst", downstream: subscriber, initial: nil, fold: fold, result: { $0 }, failure: { $0 }))
        }
    }

    /// A publisher that republishes the first element of its upstream for which a closure that can throw returns true.
    public struct TryFirstWhere<Upstream>: Publisher where Upstream: Publisher {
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
            let fold = ReducingFold<Upstream.Output, Upstream.Output, any Error>.closure { (current: Upstream.Output?, input: Upstream.Output) throws(any Error) in
                try predicate(input) ? (input, true) : (current, false)
            }
            upstream.subscribe(ReducingSubscription<Upstream.Output, Upstream.Failure, Upstream.Output, S>(name: "TryFirstWhere", downstream: subscriber, initial: nil, fold: fold, result: { $0 }, failure: { $0 }))
        }
    }
}

extension Publishers.First: Equatable where Upstream: Equatable {
    public static func == (lhs: Publishers.First<Upstream>, rhs: Publishers.First<Upstream>) -> Bool {
        lhs.upstream == rhs.upstream
    }
}

extension Publisher {
    /// Republishes the first element of the upstream and then finishes.
    public func first() -> Publishers.First<Self> {
        Publishers.First(upstream: self)
    }

    /// Republishes the first element for which a closure returns true and then finishes.
    public func first(where predicate: @escaping (Self.Output) -> Bool) -> Publishers.FirstWhere<Self> {
        Publishers.FirstWhere(upstream: self, predicate: predicate)
    }

    /// Republishes the first element for which a closure that can throw returns true and then finishes.
    public func tryFirst(where predicate: @escaping (Self.Output) throws -> Bool) -> Publishers.TryFirstWhere<Self> {
        Publishers.TryFirstWhere(upstream: self, predicate: predicate)
    }
}
