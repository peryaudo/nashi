// SPDX-License-Identifier: Apache-2.0

extension Publishers {
    /// A publisher that hands a closure each element of its upstream with the closure's last result.
    public struct Scan<Upstream, Output>: Publisher where Upstream: Publisher {
        public typealias Failure = Upstream.Failure

        public let upstream: Upstream

        public let initialResult: Output

        public let nextPartialResult: (Output, Upstream.Output) -> Output

        public init(upstream: Upstream, initialResult: Output, nextPartialResult: @escaping (Output, Upstream.Output) -> Output) {
            self.upstream = upstream
            self.initialResult = initialResult
            self.nextPartialResult = nextPartialResult
        }

        public func receive<S>(subscriber: S) where S: Subscriber, Output == S.Input, Upstream.Failure == S.Failure {
            upstream.subscribe(ScanSubscriber<Upstream.Output, S>(downstream: subscriber, initialResult: initialResult, nextPartialResult: nextPartialResult))
        }
    }

    /// A publisher that hands a closure that can throw each element of its upstream with the closure's last result.
    public struct TryScan<Upstream, Output>: Publisher where Upstream: Publisher {
        public typealias Failure = any Error

        public let upstream: Upstream

        public let initialResult: Output

        public let nextPartialResult: (Output, Upstream.Output) throws -> Output

        public init(upstream: Upstream, initialResult: Output, nextPartialResult: @escaping (Output, Upstream.Output) throws -> Output) {
            self.upstream = upstream
            self.initialResult = initialResult
            self.nextPartialResult = nextPartialResult
        }

        public func receive<S>(subscriber: S) where S: Subscriber, Output == S.Input, S.Failure == any Error {
            let initialResult = self.initialResult
            let nextPartialResult = self.nextPartialResult
            upstream.subscribe(ThrowingSubscriber<Upstream.Output, Upstream.Failure, S>(name: "TryScan", endsOnCompletion: false, downstream: subscriber, state: initialResult) { input, result in
                try nextPartialResult(result ?? initialResult, input)
            })
        }
    }
}

extension Publisher {
    /// Transforms every element with a closure that also receives its own last result.
    public func scan<T>(_ initialResult: T, _ nextPartialResult: @escaping (T, Self.Output) -> T) -> Publishers.Scan<Self, T> {
        Publishers.Scan(upstream: self, initialResult: initialResult, nextPartialResult: nextPartialResult)
    }

    /// Transforms every element with a closure that can throw and also receives its own last result.
    public func tryScan<T>(_ initialResult: T, _ nextPartialResult: @escaping (T, Self.Output) throws -> T) -> Publishers.TryScan<Self, T> {
        Publishers.TryScan(upstream: self, initialResult: initialResult, nextPartialResult: nextPartialResult)
    }
}

/// What `scan` subscribes to its upstream: it hands the upstream's subscription to the downstream
/// unchanged and replaces each element with the closure's result for it and the result before.
/// `lock` guards the result, which the closure is not called under.
final class ScanSubscriber<Input, Downstream>: Subscriber, CustomStringConvertible, CustomReflectable, CustomPlaygroundDisplayConvertible
where Downstream: Subscriber {
    typealias Failure = Downstream.Failure

    private let downstream: Downstream
    private let lock = CombineLock()
    private var result: Downstream.Input
    private let nextPartialResult: (Downstream.Input, Input) -> Downstream.Input

    init(downstream: Downstream, initialResult: Downstream.Input, nextPartialResult: @escaping (Downstream.Input, Input) -> Downstream.Input) {
        self.downstream = downstream
        self.result = initialResult
        self.nextPartialResult = nextPartialResult
    }

    func receive(subscription: any Subscription) {
        downstream.receive(subscription: subscription)
    }

    func receive(_ input: Input) -> Subscribers.Demand {
        let next = nextPartialResult(lock.withLock { result }, input)
        lock.withLock { result = next }
        return downstream.receive(next)
    }

    func receive(completion: Subscribers.Completion<Failure>) {
        downstream.receive(completion: completion)
    }

    var description: String {
        "Scan"
    }

    var customMirror: Mirror {
        Mirror(self, children: ["downstream": downstream, "result": lock.withLock { result }])
    }

    var playgroundDescription: Any {
        description
    }
}
