// SPDX-License-Identifier: Apache-2.0

extension Publishers {
    /// A publisher that folds every element of its upstream into one value with a closure and
    /// publishes that value when the upstream finishes.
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
            upstream.subscribe(ReducingSubscription<Upstream.Output, Upstream.Failure, S>(name: "Reduce", downstream: subscriber, initial: initial, failure: { $0 }) { result, input in
                result = result.map { nextPartialResult($0, input) }
                return .proceed
            })
        }
    }

    /// A publisher that folds every element of its upstream into one value with a closure that can
    /// throw and publishes that value when the upstream finishes.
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
            upstream.subscribe(ReducingSubscription<Upstream.Output, Upstream.Failure, S>(name: "TryReduce", downstream: subscriber, initial: initial, failure: { $0 }) { result, input in
                do {
                    result = try result.map { try nextPartialResult($0, input) }
                    return .proceed
                } catch {
                    return .fail(error)
                }
            })
        }
    }
}

extension Publisher {
    /// Folds every element into one value, starting from `initialResult`, and publishes it at the end.
    public func reduce<T>(_ initialResult: T, _ nextPartialResult: @escaping (T, Self.Output) -> T) -> Publishers.Reduce<Self, T> {
        Publishers.Reduce(upstream: self, initial: initialResult, nextPartialResult: nextPartialResult)
    }

    /// Folds every element into one value with a closure that can throw, and publishes it at the end.
    public func tryReduce<T>(_ initialResult: T, _ nextPartialResult: @escaping (T, Self.Output) throws -> T) -> Publishers.TryReduce<Self, T> {
        Publishers.TryReduce(upstream: self, initial: initialResult, nextPartialResult: nextPartialResult)
    }
}

/// What the step of a reducing operator decides after one element: go on, end with the result it
/// has now, or fail.
enum ReducingStep<Failure> {
    case proceed
    case finish
    case fail(Failure)
}

/// What the operators that publish at most one element at the end (`collect()`, `reduce`, `count`,
/// `min`, `max`, `contains`, `allSatisfy`, and their `try` forms) subscribe to their upstream; it
/// is also the subscription their downstream receives.
///
/// Once the downstream has the subscription it asks the upstream for an unlimited demand and hands
/// back nothing for each element; the downstream's requests only allow the result to be sent.
/// `step` folds each element into `result`, which starts as `initial` (`nil` for the comparisons,
/// whose first element becomes the result). When the upstream finishes, or `step` ends early after
/// cancelling the upstream, the result (if any) and the end go out at once if the downstream has
/// requested anything, and otherwise at its first request. A failure, of the upstream or of `step`,
/// goes out at once. An element or an end the upstream sends while `step` runs waits until it
/// returns, so elements are folded in the order they came. `lock` guards every stored `var`.
final class ReducingSubscription<Input, Failure, Downstream>: Subscriber, Subscription, CustomStringConvertible, CustomReflectable, CustomPlaygroundDisplayConvertible
where Failure: Error, Downstream: Subscriber {
    typealias Output = Downstream.Input

    private enum Status {
        case awaitingSubscription
        case subscribed(any Subscription)
        /// The upstream finished, or the step ended early; the result waits for a request.
        case finished
        case terminal
    }

    private let name: String
    private let downstream: Downstream
    private let initial: Output?
    private let failure: (Failure) -> Downstream.Failure
    private let children: ((Output?) -> [(String, Any)])?
    private let step: (inout Output?, Input) -> ReducingStep<Downstream.Failure>
    private let lock = CombineLock()
    private var status = Status.awaitingSubscription
    private var result: Output?
    private var requested = false
    private var stepping = false
    private var pending: [Input] = []

    init(name: String, downstream: Downstream, initial: Output?, failure: @escaping (Failure) -> Downstream.Failure, children: ((Output?) -> [(String, Any)])? = nil, step: @escaping (inout Output?, Input) -> ReducingStep<Downstream.Failure>) {
        self.name = name
        self.downstream = downstream
        self.initial = initial
        self.result = initial
        self.failure = failure
        self.children = children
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
        let stillSubscribed = lock.withLock { () -> Bool in
            guard case .subscribed = status else { return false }
            return true
        }
        if stillSubscribed {
            subscription.request(.unlimited)
        }
    }

    func receive(_ input: Input) -> Subscribers.Demand {
        let taken = lock.withLock { () -> Output?? in
            guard case .subscribed = status else { return nil }
            if stepping {
                pending.append(input)
                return nil
            }
            stepping = true
            defer { result = nil }
            return .some(result)
        }
        guard case .some(var current) = taken else { return .none }
        var element = input
        while true {
            switch step(&current, element) {
            case .proceed:
                let next = lock.withLock { () -> Input? in
                    guard isOpen, !pending.isEmpty else {
                        if isOpen { result = current }
                        stepping = false
                        pending.removeAll()
                        return nil
                    }
                    return pending.removeFirst()
                }
                guard let next else {
                    deliverIfRequested()
                    return .none
                }
                element = next
            case .finish:
                let (open, upstream) = lock.withLock { () -> (Bool, (any Subscription)?) in
                    stepping = false
                    pending.removeAll()
                    guard isOpen else { return (false, nil) }
                    result = current
                    defer { status = .finished }
                    guard case .subscribed(let upstream) = status else { return (true, nil) }
                    return (true, upstream)
                }
                guard open else { return .none }
                upstream?.cancel()
                deliverIfRequested()
                return .none
            case .fail(let error):
                let (open, upstream) = lock.withLock { () -> (Bool, (any Subscription)?) in
                    stepping = false
                    pending.removeAll()
                    guard isOpen else { return (false, nil) }
                    defer { status = .terminal }
                    guard case .subscribed(let upstream) = status else { return (true, nil) }
                    return (true, upstream)
                }
                guard open else { return .none }
                upstream?.cancel()
                downstream.receive(completion: .failure(error))
                return .none
            }
        }
    }

    /// Whether the result can still go out: subscribed, or finished and waiting. Called under `lock`.
    private var isOpen: Bool {
        switch status {
        case .subscribed, .finished: true
        case .awaitingSubscription, .terminal: false
        }
    }

    func receive(completion: Subscribers.Completion<Failure>) {
        let passes = lock.withLock { () -> Bool in
            guard case .subscribed = status else { return false }
            switch completion {
            case .finished:
                status = .finished
            case .failure:
                status = .terminal
            }
            return true
        }
        guard passes else { return }
        switch completion {
        case .finished:
            deliverIfRequested()
        case .failure(let error):
            downstream.receive(completion: .failure(failure(error)))
        }
    }

    func request(_ demand: Subscribers.Demand) {
        guard demand > .none else { return }
        lock.withLock { requested = true }
        deliverIfRequested()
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

    /// Sends the result and the end once both the end has come and the downstream has requested.
    private func deliverIfRequested() {
        let ready = lock.withLock { () -> (ready: Bool, result: Output?) in
            guard case .finished = status, requested, !stepping else { return (false, nil) }
            status = .terminal
            return (true, result)
        }
        guard ready.ready else { return }
        if let value = ready.result {
            _ = downstream.receive(value)
        }
        downstream.receive(completion: .finished)
    }

    var description: String {
        name
    }

    var customMirror: Mirror {
        let (current, state) = lock.withLock { (result, status) }
        let shown = children?(current) ?? [("downstream", downstream), ("result", current as Any), ("initial", initial as Any), ("status", state)]
        return Mirror(self, children: shown.map { (label: $0.0, value: $0.1) })
    }

    var playgroundDescription: Any {
        description
    }
}
