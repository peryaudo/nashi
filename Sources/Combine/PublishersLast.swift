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
            let latest = LatestMatch<Upstream.Output>()
            let fold = ReducingFold<Upstream.Output, Upstream.Output, S.Failure>.closure { _, input in
                (latest.update(input, matches: predicate(input)), false)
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
            let latest = LatestMatch<Upstream.Output>()
            let fold = ReducingFold<Upstream.Output, Upstream.Output, any Error>.closure { (_: Upstream.Output?, input: Upstream.Output) throws(any Error) in
                (latest.update(input, matches: try predicate(input)), false)
            }
            upstream.subscribe(ReducingSubscription<Upstream.Output, Upstream.Failure, Upstream.Output, S>(name: "TryLastWhere", downstream: subscriber, initial: nil, fold: fold, result: { $0 }, failure: { $0 }))
        }
    }
}

/// The last matching element of one subscription of `last(where:)` or `tryLast(where:)`, kept apart
/// from the state snapshot a fold receives, so that a match made by an element the closure sent
/// re-entrantly survives the outer element when that one does not match.
private final class LatestMatch<Element> {
    private let lock = CombineLock()
    private var element: Element?

    /// Records `input` if it matches and returns the last match so far.
    func update(_ input: Element, matches: Bool) -> Element? {
        lock.withLock {
            if matches {
                element = input
            }
            return element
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
