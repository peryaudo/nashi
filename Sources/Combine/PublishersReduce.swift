// SPDX-License-Identifier: Apache-2.0

extension Publishers {
    /// A publisher that accumulates the elements of its upstream with a closure and publishes the result when the upstream finishes.
    public struct Reduce<Upstream, Output>: Publisher where Upstream: Publisher {
        public typealias Failure = Upstream.Failure

        public let upstream: Upstream

        public let initial: Output

        public let nextPartialResult: (Output, Upstream.Output) -> Output

        public init(upstream: Upstream, initial: Output, nextPartialResult: @escaping (Output, Upstream.Output) -> Output) {
            self.upstream = upstream
            self.initial = initial
            self.nextPartialResult = nextPartialResult
        }

        public func receive<S>(subscriber: S) where S: Subscriber, Output == S.Input, Upstream.Failure == S.Failure {
            let initial = self.initial
            let nextPartialResult = self.nextPartialResult
            let fold = ReducingFold<Upstream.Output, Output, S.Failure>.closure { result, input in
                (nextPartialResult(result ?? initial, input), false)
            }
            upstream.subscribe(ReducingSubscription(name: "Reduce", downstream: subscriber, initial: initial, fold: fold, result: { $0 }, failure: { $0 }))
        }
    }

    /// A publisher that accumulates the elements of its upstream with a closure that can throw and publishes the result when the upstream finishes.
    public struct TryReduce<Upstream, Output>: Publisher where Upstream: Publisher {
        public typealias Failure = any Error

        public let upstream: Upstream

        public let initial: Output

        public let nextPartialResult: (Output, Upstream.Output) throws -> Output

        public init(upstream: Upstream, initial: Output, nextPartialResult: @escaping (Output, Upstream.Output) throws -> Output) {
            self.upstream = upstream
            self.initial = initial
            self.nextPartialResult = nextPartialResult
        }

        public func receive<S>(subscriber: S) where S: Subscriber, Output == S.Input, S.Failure == any Error {
            let initial = self.initial
            let nextPartialResult = self.nextPartialResult
            let fold = ReducingFold<Upstream.Output, Output, any Error>.closure { (result: Output?, input: Upstream.Output) throws(any Error) in
                (try nextPartialResult(result ?? initial, input), false)
            }
            upstream.subscribe(ReducingSubscription<Upstream.Output, Upstream.Failure, Output, S>(name: "TryReduce", downstream: subscriber, initial: initial, fold: fold, result: { $0 }, failure: { $0 }))
        }
    }
}

extension Publisher {
    /// Accumulates the elements with a closure and publishes the result when the upstream finishes.
    public func reduce<T>(_ initialResult: T, _ nextPartialResult: @escaping (T, Self.Output) -> T) -> Publishers.Reduce<Self, T> {
        Publishers.Reduce(upstream: self, initial: initialResult, nextPartialResult: nextPartialResult)
    }

    /// Accumulates the elements with a closure that can throw and publishes the result when the upstream finishes.
    public func tryReduce<T>(_ initialResult: T, _ nextPartialResult: @escaping (T, Self.Output) throws -> T) -> Publishers.TryReduce<Self, T> {
        Publishers.TryReduce(upstream: self, initial: initialResult, nextPartialResult: nextPartialResult)
    }
}
