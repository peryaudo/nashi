// SPDX-License-Identifier: Apache-2.0

extension Publishers {
    /// A publisher that publishes the last element of its upstream once the upstream finished.
    public struct Last<Upstream>: Publisher where Upstream: Publisher {
        public typealias Output = Upstream.Output

        public typealias Failure = Upstream.Failure

        public let upstream: Upstream

        public init(upstream: Upstream) {
            self.upstream = upstream
        }

        public func receive<S>(subscriber: S) where S: Subscriber, Upstream.Failure == S.Failure, Upstream.Output == S.Input {
            let fold = ReducingFold<Upstream.Output, Upstream.Output, S.Failure>.inPlace { last, input in
                last = input
            }
            upstream.subscribe(ReducingSubscription(name: "Last", downstream: subscriber, initial: nil, fold: fold, result: { $0 }, failure: { $0 }))
        }
    }

    /// A publisher that publishes the last element of its upstream for which a closure returns true, once the upstream finished.
    public struct LastWhere<Upstream>: Publisher where Upstream: Publisher {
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
                (predicate(input) ? input : current, false)
            }
            upstream.subscribe(ReducingSubscription(name: "LastWhere", downstream: subscriber, initial: nil, fold: fold, result: { $0 }, failure: { $0 }))
        }
    }

    /// A publisher that publishes the last element of its upstream for which a closure that can throw returns true, once the upstream finished.
    public struct TryLastWhere<Upstream>: Publisher where Upstream: Publisher {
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
                (try predicate(input) ? input : current, false)
            }
            upstream.subscribe(ReducingSubscription<Upstream.Output, Upstream.Failure, Upstream.Output, S>(name: "TryLastWhere", downstream: subscriber, initial: nil, fold: fold, result: { $0 }, failure: { $0 }))
        }
    }
}

extension Publishers.Last: Equatable where Upstream: Equatable {
    public static func == (lhs: Publishers.Last<Upstream>, rhs: Publishers.Last<Upstream>) -> Bool {
        lhs.upstream == rhs.upstream
    }
}

extension Publisher {
    /// Publishes the last element of the upstream once the upstream finished.
    public func last() -> Publishers.Last<Self> {
        Publishers.Last(upstream: self)
    }

    /// Publishes the last element for which a closure returns true, once the upstream finished.
    public func last(where predicate: @escaping (Self.Output) -> Bool) -> Publishers.LastWhere<Self> {
        Publishers.LastWhere(upstream: self, predicate: predicate)
    }

    /// Publishes the last element for which a closure that can throw returns true, once the upstream finished.
    public func tryLast(where predicate: @escaping (Self.Output) throws -> Bool) -> Publishers.TryLastWhere<Self> {
        Publishers.TryLastWhere(upstream: self, predicate: predicate)
    }
}
