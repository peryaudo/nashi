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
            let nextPartialResult = self.nextPartialResult
            upstream.subscribe(ReduceProducer<Upstream.Output, Upstream.Failure, S>(name: "Reduce", downstream: subscriber, initial: initial, convertFailure: { $0 }) { result, input in
                if let accumulated = result {
                    result = nextPartialResult(accumulated, input)
                }
                return .continue
            })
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
            let nextPartialResult = self.nextPartialResult
            upstream.subscribe(ReduceProducer<Upstream.Output, Upstream.Failure, S>(name: "TryReduce", downstream: subscriber, initial: initial, convertFailure: { $0 }) { result, input in
                guard let accumulated = result else { return .continue }
                do {
                    result = try nextPartialResult(accumulated, input)
                    return .continue
                } catch {
                    return .fail(error)
                }
            })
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
