// SPDX-License-Identifier: Apache-2.0

extension Publishers {
    /// A publisher that publishes, when its upstream finishes, the element that no later element
    /// came before in the order a closure gives.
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
            upstream.subscribe(ReducingSubscription<Upstream.Output, Upstream.Failure, S>(name: "Comparison", downstream: subscriber, initial: nil, failure: { $0 }) { result, input in
                if let current = result {
                    if areInIncreasingOrder(input, current) {
                        result = input
                    }
                } else {
                    result = input
                }
                return .proceed
            })
        }
    }

    /// A publisher that publishes, when its upstream finishes, the element that no later element
    /// came before in the order a closure that can throw gives.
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
            upstream.subscribe(ReducingSubscription<Upstream.Output, Upstream.Failure, S>(name: "TryComparison", downstream: subscriber, initial: nil, failure: { $0 }) { result, input in
                do {
                    if let current = result {
                        if try areInIncreasingOrder(input, current) {
                            result = input
                        }
                    } else {
                        result = input
                    }
                    return .proceed
                } catch {
                    return .fail(error)
                }
            })
        }
    }
}

extension Publisher {
    /// Publishes the smallest element in the order the closure gives once the upstream finishes.
    public func min(by areInIncreasingOrder: @escaping (Self.Output, Self.Output) -> Bool) -> Publishers.Comparison<Self> {
        Publishers.Comparison(upstream: self, areInIncreasingOrder: areInIncreasingOrder)
    }

    /// Publishes the largest element in the order the closure gives once the upstream finishes.
    public func max(by areInIncreasingOrder: @escaping (Self.Output, Self.Output) -> Bool) -> Publishers.Comparison<Self> {
        Publishers.Comparison(upstream: self) { areInIncreasingOrder($1, $0) }
    }

    /// Publishes the smallest element in the order a closure that can throw gives.
    public func tryMin(by areInIncreasingOrder: @escaping (Self.Output, Self.Output) throws -> Bool) -> Publishers.TryComparison<Self> {
        Publishers.TryComparison(upstream: self, areInIncreasingOrder: areInIncreasingOrder)
    }

    /// Publishes the largest element in the order a closure that can throw gives.
    public func tryMax(by areInIncreasingOrder: @escaping (Self.Output, Self.Output) throws -> Bool) -> Publishers.TryComparison<Self> {
        Publishers.TryComparison(upstream: self) { try areInIncreasingOrder($1, $0) }
    }
}

extension Publisher where Self.Output: Comparable {
    /// Publishes the smallest element once the upstream finishes.
    public func min() -> Publishers.Comparison<Self> {
        min(by: <)
    }
}

extension Publisher where Self.Output: Comparable {
    /// Publishes the largest element once the upstream finishes.
    public func max() -> Publishers.Comparison<Self> {
        max(by: <)
    }
}
