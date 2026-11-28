// SPDX-License-Identifier: Apache-2.0

extension Publishers {
    /// A publisher that publishes one element of its upstream, chosen by an ordering closure, when the upstream finishes.
    public struct Comparison<Upstream>: Publisher where Upstream: Publisher {
        public typealias Output = Upstream.Output

        public typealias Failure = Upstream.Failure

        public let upstream: Upstream

        public let areInIncreasingOrder: (Upstream.Output, Upstream.Output) -> Bool

        public init(upstream: Upstream, areInIncreasingOrder: @escaping (Upstream.Output, Upstream.Output) -> Bool) {
            self.upstream = upstream
            self.areInIncreasingOrder = areInIncreasingOrder
        }

        public func receive<S>(subscriber: S) where S: Subscriber, Upstream.Failure == S.Failure, Upstream.Output == S.Input {
            let areInIncreasingOrder = self.areInIncreasingOrder
            upstream.subscribe(ReduceProducer<Upstream.Output, Upstream.Failure, S>(name: "Comparison", downstream: subscriber, initial: nil, convertFailure: { $0 }) { result, input in
                guard let kept = result else {
                    result = input
                    return .continue
                }
                if areInIncreasingOrder(input, kept) {
                    result = input
                }
                return .continue
            })
        }
    }

    /// A publisher that publishes one element of its upstream, chosen by an ordering closure that can throw, when the upstream finishes.
    public struct TryComparison<Upstream>: Publisher where Upstream: Publisher {
        public typealias Output = Upstream.Output

        public typealias Failure = any Error

        public let upstream: Upstream

        public let areInIncreasingOrder: (Upstream.Output, Upstream.Output) throws -> Bool

        public init(upstream: Upstream, areInIncreasingOrder: @escaping (Upstream.Output, Upstream.Output) throws -> Bool) {
            self.upstream = upstream
            self.areInIncreasingOrder = areInIncreasingOrder
        }

        public func receive<S>(subscriber: S) where S: Subscriber, Upstream.Output == S.Input, S.Failure == any Error {
            let areInIncreasingOrder = self.areInIncreasingOrder
            upstream.subscribe(ReduceProducer<Upstream.Output, Upstream.Failure, S>(name: "TryComparison", downstream: subscriber, initial: nil, convertFailure: { $0 }) { result, input in
                guard let kept = result else {
                    result = input
                    return .continue
                }
                do {
                    if try areInIncreasingOrder(input, kept) {
                        result = input
                    }
                } catch {
                    return .fail(error)
                }
                return .continue
            })
        }
    }
}

extension Publisher where Self.Output: Comparable {
    /// Publishes the least element when the upstream finishes.
    public func min() -> Publishers.Comparison<Self> {
        Publishers.Comparison(upstream: self, areInIncreasingOrder: { $0 < $1 })
    }

    /// Publishes the greatest element when the upstream finishes.
    public func max() -> Publishers.Comparison<Self> {
        Publishers.Comparison(upstream: self, areInIncreasingOrder: { $1 < $0 })
    }
}

extension Publisher {
    /// Publishes the least element by an ordering closure when the upstream finishes.
    public func min(by areInIncreasingOrder: @escaping (Self.Output, Self.Output) -> Bool) -> Publishers.Comparison<Self> {
        Publishers.Comparison(upstream: self, areInIncreasingOrder: areInIncreasingOrder)
    }

    /// Publishes the greatest element by an ordering closure when the upstream finishes.
    public func max(by areInIncreasingOrder: @escaping (Self.Output, Self.Output) -> Bool) -> Publishers.Comparison<Self> {
        Publishers.Comparison(upstream: self, areInIncreasingOrder: { areInIncreasingOrder($1, $0) })
    }

    /// Publishes the least element by an ordering closure that can throw when the upstream finishes.
    public func tryMin(by areInIncreasingOrder: @escaping (Self.Output, Self.Output) throws -> Bool) -> Publishers.TryComparison<Self> {
        Publishers.TryComparison(upstream: self, areInIncreasingOrder: areInIncreasingOrder)
    }

    /// Publishes the greatest element by an ordering closure that can throw when the upstream finishes.
    public func tryMax(by areInIncreasingOrder: @escaping (Self.Output, Self.Output) throws -> Bool) -> Publishers.TryComparison<Self> {
        Publishers.TryComparison(upstream: self, areInIncreasingOrder: { try areInIncreasingOrder($1, $0) })
    }
}
