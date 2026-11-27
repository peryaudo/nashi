// SPDX-License-Identifier: Apache-2.0

extension Publishers {
    /// A publisher that folds the elements of its upstream into one value with a closure.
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
            upstream.subscribe(ReducingSubscription<Upstream.Output, Output, Upstream.Failure, S>(
                name: "Reduce", downstream: subscriber, initial: initial, mapFailure: { $0 }
            ) { result, input in
                result = nextPartialResult(result!, input)
                return .proceed
            })
        }
    }

    /// A publisher that folds the elements of its upstream into one value with a closure that can throw.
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
            upstream.subscribe(ReducingSubscription<Upstream.Output, Output, Upstream.Failure, S>(
                name: "TryReduce", downstream: subscriber, initial: initial, mapFailure: { $0 }
            ) { result, input in
                do {
                    result = try nextPartialResult(result!, input)
                    return .proceed
                } catch {
                    return .fail(error)
                }
            })
        }
    }
}

extension Publisher {
    /// Folds the elements into one value, published when the upstream finishes.
    public func reduce<T>(_ initialResult: T, _ nextPartialResult: @escaping (T, Self.Output) -> T) -> Publishers.Reduce<Self, T> {
        Publishers.Reduce(upstream: self, initial: initialResult, nextPartialResult: nextPartialResult)
    }

    /// Folds the elements into one value with a closure that can throw.
    public func tryReduce<T>(_ initialResult: T, _ nextPartialResult: @escaping (T, Self.Output) throws -> T) -> Publishers.TryReduce<Self, T> {
        Publishers.TryReduce(upstream: self, initial: initialResult, nextPartialResult: nextPartialResult)
    }
}

/// What an operator that publishes one value at the end subscribes to its upstream (`reduce`,
/// `count`, `min`, `contains`, `allSatisfy`, `collect()`, and their `try` forms); it is also the
/// subscription its downstream receives.
///
/// Once the downstream has the subscription it asks the upstream for an unlimited demand, and it
/// never passes a request of the downstream on. `step` folds each element into `result`; it can
/// end the stream early with the result or with a failure, and then the upstream is cancelled. The
/// result and the normal end are published as soon as the downstream has requested anything; a
/// failure is published at once. An element or a completion that arrives while `step` runs is
/// handled in order once it returns. `lock` guards every field but the constants, and no closure,
/// the upstream, or the downstream is called under it.
final class ReducingSubscription<Input, Output, UpstreamFailure, Downstream>: Subscriber, Subscription, CustomStringConvertible, CustomReflectable, CustomPlaygroundDisplayConvertible
where UpstreamFailure: Error, Downstream: Subscriber, Downstream.Input == Output {
    typealias Failure = UpstreamFailure

    /// What `step` made of an element.
    enum Outcome {
        /// Keep going.
        case proceed
        /// The result is final: cancel the upstream and publish it.
        case finish
        /// Cancel the upstream and fail the downstream with the error.
        case fail(Downstream.Failure)
    }

    private enum Status {
        case awaitingSubscription
        case subscribed(any Subscription)
        /// Ended with a result that waits for the downstream to request something.
        case pending
        case terminal
    }

    private let name: String
    private let downstream: Downstream
    private let initial: Output?
    private let mapFailure: (UpstreamFailure) -> Downstream.Failure
    private let step: (inout Output?, Input) -> Outcome
    private let mirrorChildren: ((Output?) -> KeyValuePairs<String, Any>)?
    private let lock = CombineLock()
    private var status = Status.awaitingSubscription
    private var result: Output?
    private var requested = false
    /// Set while `step` runs; what the upstream sends meanwhile waits in the two fields below.
    private var stepping = false
    private var reentrantInputs: [Input] = []
    private var reentrantCompletion: Subscribers.Completion<UpstreamFailure>?

    init(name: String, downstream: Downstream, initial: Output?, mapFailure: @escaping (UpstreamFailure) -> Downstream.Failure,
         mirrorChildren: ((Output?) -> KeyValuePairs<String, Any>)? = nil, step: @escaping (inout Output?, Input) -> Outcome) {
        self.name = name
        self.downstream = downstream
        self.initial = initial
        self.result = initial
        self.mapFailure = mapFailure
        self.mirrorChildren = mirrorChildren
        self.step = step
    }

    func receive(subscription: any Subscription) {
        let accepted = lock.withLock { () -> Bool in
            guard case .awaitingSubscription = status else { return false }
            status = .subscribed(subscription)
            return true
        }
        guard accepted else {
            subscription.cancel()
            return
        }
        downstream.receive(subscription: self)
        let current = lock.withLock { status }
        guard case .subscribed(let upstream) = current else { return }
        upstream.request(.unlimited)
    }

    func receive(_ input: Input) -> Subscribers.Demand {
        let taken = lock.withLock { () -> (Output?)? in
            guard case .subscribed = status else { return nil }
            if stepping {
                if reentrantCompletion == nil { reentrantInputs.append(input) }
                return nil
            }
            stepping = true
            defer { result = nil }
            return .some(result)
        }
        guard case .some(var current) = taken else { return .none }
        var input = input
        while true {
            let outcome = step(&current, input)
            let (ended, next, deliver, completion) = lock.withLock {
                () -> (Status, Input?, Bool, Subscribers.Completion<UpstreamFailure>?) in
                let ended = status
                if case .subscribed = ended, case .proceed = outcome, !reentrantInputs.isEmpty {
                    return (ended, reentrantInputs.removeFirst(), false, nil)
                }
                result = current
                stepping = false
                reentrantInputs = []
                let completion = reentrantCompletion
                reentrantCompletion = nil
                guard case .subscribed = ended else { return (ended, nil, false, nil) }
                switch outcome {
                case .proceed:
                    return (ended, nil, false, completion)
                case .finish:
                    status = requested ? .terminal : .pending
                    return (ended, nil, requested, nil)
                case .fail:
                    status = .terminal
                    return (ended, nil, false, nil)
                }
            }
            if let next {
                input = next
                continue
            }
            guard case .subscribed(let upstream) = ended else { return .none }
            switch outcome {
            case .proceed:
                if let completion { receive(completion: completion) }
            case .finish:
                upstream.cancel()
                if deliver { publishResult() }
            case .fail(let error):
                upstream.cancel()
                downstream.receive(completion: .failure(error))
            }
            return .none
        }
    }

    func receive(completion: Subscribers.Completion<UpstreamFailure>) {
        let deliver = lock.withLock { () -> Bool? in
            guard case .subscribed = status else { return nil }
            if stepping {
                if reentrantCompletion == nil { reentrantCompletion = completion }
                return nil
            }
            if case .finished = completion, !requested {
                status = .pending
                return false
            }
            status = .terminal
            return true
        }
        guard deliver == true else { return }
        switch completion {
        case .finished:
            publishResult()
        case .failure(let error):
            downstream.receive(completion: .failure(mapFailure(error)))
        }
    }

    func request(_ demand: Subscribers.Demand) {
        guard demand > .none else { return }
        let deliver = lock.withLock { () -> Bool in
            switch status {
            case .subscribed:
                requested = true
                return false
            case .pending:
                status = .terminal
                return true
            case .awaitingSubscription, .terminal:
                return false
            }
        }
        if deliver { publishResult() }
    }

    func cancel() {
        let ended = lock.withLock { () -> Status in
            let ended = status
            status = .terminal
            return ended
        }
        if case .subscribed(let upstream) = ended {
            upstream.cancel()
        }
    }

    private func publishResult() {
        let value = lock.withLock { result }
        if let value {
            _ = downstream.receive(value)
        }
        downstream.receive(completion: .finished)
    }

    var description: String {
        name
    }

    var customMirror: Mirror {
        let (status, result) = lock.withLock { (self.status, self.result) }
        if let mirrorChildren {
            return Mirror(self, children: mirrorChildren(result))
        }
        return Mirror(self, children: ["downstream": downstream, "result": result as Any, "initial": initial as Any, "status": status])
    }

    var playgroundDescription: Any {
        description
    }
}
