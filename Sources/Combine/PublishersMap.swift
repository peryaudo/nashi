// SPDX-License-Identifier: Apache-2.0

extension Publishers {
    /// A publisher that transforms every element of its upstream with a closure.
    public struct Map<Upstream, Output>: Publisher where Upstream: Publisher {
        public typealias Failure = Upstream.Failure

        public let upstream: Upstream

        public let transform: (Upstream.Output) -> Output

        public init(upstream: Upstream, transform: @escaping (Upstream.Output) -> Output) {
            self.upstream = upstream
            self.transform = transform
        }

        public func receive<S>(subscriber: S) where S: Subscriber, Output == S.Input, Upstream.Failure == S.Failure {
            upstream.subscribe(ForwardingSubscriber<Upstream.Output, Upstream.Failure, S>(name: "Map", downstream: subscriber, value: transform, failure: { $0 }))
        }
    }

    /// A publisher that transforms every element of its upstream with a closure that can throw.
    public struct TryMap<Upstream, Output>: Publisher where Upstream: Publisher {
        public typealias Failure = any Error

        public let upstream: Upstream

        public let transform: (Upstream.Output) throws -> Output

        public init(upstream: Upstream, transform: @escaping (Upstream.Output) throws -> Output) {
            self.upstream = upstream
            self.transform = transform
        }

        public func receive<S>(subscriber: S) where S: Subscriber, Output == S.Input, S.Failure == any Error {
            let transform = self.transform
            upstream.subscribe(ThrowingSubscriber<Upstream.Output, Upstream.Failure, S>(name: "TryMap", endsOnCompletion: true, downstream: subscriber, state: nil) { input, _ in
                try transform(input)
            })
        }
    }
}

extension Publishers.Map {
    public func map<T>(_ transform: @escaping (Output) -> T) -> Publishers.Map<Upstream, T> {
        let first = self.transform
        return .init(upstream: upstream) { transform(first($0)) }
    }

    public func tryMap<T>(_ transform: @escaping (Output) throws -> T) -> Publishers.TryMap<Upstream, T> {
        let first = self.transform
        return .init(upstream: upstream) { try transform(first($0)) }
    }
}

extension Publishers.TryMap {
    public func map<T>(_ transform: @escaping (Output) -> T) -> Publishers.TryMap<Upstream, T> {
        let first = self.transform
        return .init(upstream: upstream) { transform(try first($0)) }
    }

    public func tryMap<T>(_ transform: @escaping (Output) throws -> T) -> Publishers.TryMap<Upstream, T> {
        let first = self.transform
        return .init(upstream: upstream) { try transform(try first($0)) }
    }
}

extension Publisher {
    /// Transforms every element with a closure.
    public func map<T>(_ transform: @escaping (Self.Output) -> T) -> Publishers.Map<Self, T> {
        Publishers.Map(upstream: self, transform: transform)
    }

    /// Transforms every element with a closure that can throw.
    public func tryMap<T>(_ transform: @escaping (Self.Output) throws -> T) -> Publishers.TryMap<Self, T> {
        Publishers.TryMap(upstream: self, transform: transform)
    }

    /// Replaces the elements that are nil with an element.
    public func replaceNil<T>(with output: T) -> Publishers.Map<Self, T> where Self.Output == T? {
        Publishers.Map(upstream: self) { $0 ?? output }
    }
}

/// What an operator that keeps no state of its own subscribes to its upstream.
///
/// It hands the upstream's subscription to the downstream unchanged, so requests and cancels go
/// straight to the upstream, and it passes on every element and completion it receives,
/// converted with `value` and `failure`.
final class ForwardingSubscriber<Input, Failure, Downstream>: Subscriber, CustomStringConvertible, CustomReflectable, CustomPlaygroundDisplayConvertible
where Failure: Error, Downstream: Subscriber {
    private let name: String
    private let downstream: Downstream
    private let value: (Input) -> Downstream.Input
    private let failure: (Failure) -> Downstream.Failure
    private let children: [(String, Any)]

    init(name: String, downstream: Downstream, children: [(String, Any)] = [], value: @escaping (Input) -> Downstream.Input, failure: @escaping (Failure) -> Downstream.Failure) {
        self.name = name
        self.downstream = downstream
        self.children = children
        self.value = value
        self.failure = failure
    }

    func receive(subscription: any Subscription) {
        downstream.receive(subscription: subscription)
    }

    func receive(_ input: Input) -> Subscribers.Demand {
        downstream.receive(value(input))
    }

    func receive(completion: Subscribers.Completion<Failure>) {
        switch completion {
        case .finished:
            downstream.receive(completion: .finished)
        case .failure(let error):
            downstream.receive(completion: .failure(failure(error)))
        }
    }

    var description: String {
        name
    }

    var customMirror: Mirror {
        Mirror(self, children: children.map { (label: $0.0, value: $0.1) })
    }

    var playgroundDescription: Any {
        description
    }
}

/// What an operator whose closure can throw subscribes to its upstream; it is also the
/// subscription its downstream receives.
///
/// When the closure throws, it cancels the upstream and fails the downstream with the error. A
/// completion is passed on only while it has not ended, by a throw, a cancel, or, where
/// `endsOnCompletion` is set (`tryMap`), a completion; elements are transformed and delivered
/// whatever its state. `state` is what the closure carries from one element to the next (the
/// last result of `tryScan`), or `nil`. `lock` guards `status` and `state`, so a `cancel()` or a
/// request from one thread may meet a delivery on another.
final class ThrowingSubscriber<Input, Failure, Downstream>: Subscriber, Subscription, CustomStringConvertible, CustomReflectable, CustomPlaygroundDisplayConvertible
where Failure: Error, Downstream: Subscriber, Downstream.Failure == any Error {
    private enum Status {
        case awaitingSubscription
        case subscribed(any Subscription)
        case terminal
    }

    private let name: String
    private let endsOnCompletion: Bool
    private let downstream: Downstream
    private let lock = CombineLock()
    private var status = Status.awaitingSubscription
    /// The last result of the closure, for an operator that keeps one; `nil` for one that does not.
    private var state: Downstream.Input?
    private let step: (Input, Downstream.Input?) throws -> Downstream.Input

    init(name: String, endsOnCompletion: Bool, downstream: Downstream, state: Downstream.Input?, step: @escaping (Input, Downstream.Input?) throws -> Downstream.Input) {
        self.name = name
        self.endsOnCompletion = endsOnCompletion
        self.downstream = downstream
        self.state = state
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
    }

    func receive(_ input: Input) -> Subscribers.Demand {
        let last = lock.withLock { state }
        let output: Downstream.Input
        do {
            output = try step(input, last)
        } catch {
            let ended = lock.withLock { () -> Status in
                let ended = status
                status = .terminal
                return ended
            }
            if case .subscribed(let subscription) = ended {
                subscription.cancel()
            }
            downstream.receive(completion: .failure(error))
            return .none
        }
        if last != nil {
            lock.withLock { state = output }
        }
        return downstream.receive(output)
    }

    func receive(completion: Subscribers.Completion<Failure>) {
        let passes = lock.withLock { () -> Bool in
            if case .terminal = status { return false }
            if endsOnCompletion {
                status = .terminal
            }
            return true
        }
        guard passes else { return }
        switch completion {
        case .finished:
            downstream.receive(completion: .finished)
        case .failure(let error):
            downstream.receive(completion: .failure(error))
        }
    }

    func request(_ demand: Subscribers.Demand) {
        let current = lock.withLock { status }
        guard case .subscribed(let subscription) = current else { return }
        subscription.request(demand)
    }

    func cancel() {
        let ended = lock.withLock { () -> Status in
            let ended = status
            status = .terminal
            return ended
        }
        if case .subscribed(let subscription) = ended {
            subscription.cancel()
        }
    }

    var description: String {
        name
    }

    var customMirror: Mirror {
        let (status, state) = lock.withLock { (self.status, self.state) }
        guard let state else { return Mirror(self, children: [:]) }
        return Mirror(self, children: ["downstream": downstream, "status": status, "result": state])
    }

    var playgroundDescription: Any {
        description
    }
}
