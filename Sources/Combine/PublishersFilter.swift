// SPDX-License-Identifier: Apache-2.0

extension Publishers {
    /// A publisher that passes on the elements of its upstream for which a closure returns true.
    public struct Filter<Upstream>: Publisher where Upstream: Publisher {
        public typealias Output = Upstream.Output

        public typealias Failure = Upstream.Failure

        public let upstream: Upstream

        public let isIncluded: (Upstream.Output) -> Bool

        public init(upstream: Upstream, isIncluded: @escaping (Upstream.Output) -> Bool) {
            self.upstream = upstream
            self.isIncluded = isIncluded
        }

        public func receive<S>(subscriber: S) where S: Subscriber, Upstream.Failure == S.Failure, Upstream.Output == S.Input {
            let isIncluded = self.isIncluded
            upstream.subscribe(DroppingSubscriber<Upstream.Output, Upstream.Failure, S>(name: "Filter", downstream: subscriber) { input in
                isIncluded(input) ? input : nil
            })
        }
    }

    /// A publisher that passes on the elements of its upstream for which a closure that can throw returns true.
    public struct TryFilter<Upstream>: Publisher where Upstream: Publisher {
        public typealias Output = Upstream.Output

        public typealias Failure = any Error

        public let upstream: Upstream

        public let isIncluded: (Upstream.Output) throws -> Bool

        public init(upstream: Upstream, isIncluded: @escaping (Upstream.Output) throws -> Bool) {
            self.upstream = upstream
            self.isIncluded = isIncluded
        }

        public func receive<S>(subscriber: S) where S: Subscriber, Upstream.Output == S.Input, S.Failure == any Error {
            let isIncluded = self.isIncluded
            upstream.subscribe(DroppingSubscription<Upstream.Output, Upstream.Failure, S>(name: "TryFilter", keepsLast: false, downstream: subscriber, failure: { $0 }) { input, _ in
                do {
                    return try isIncluded(input) ? .publish(input) : .drop
                } catch {
                    return .fail(error)
                }
            })
        }
    }
}

extension Publishers.Filter {
    public func filter(_ isIncluded: @escaping (Publishers.Filter<Upstream>.Output) -> Bool) -> Publishers.Filter<Upstream> {
        let first = self.isIncluded
        return .init(upstream: upstream) { first($0) && isIncluded($0) }
    }

    public func tryFilter(_ isIncluded: @escaping (Publishers.Filter<Upstream>.Output) throws -> Bool) -> Publishers.TryFilter<Upstream> {
        let first = self.isIncluded
        return .init(upstream: upstream) { try first($0) && isIncluded($0) }
    }
}

extension Publishers.TryFilter {
    public func filter(_ isIncluded: @escaping (Publishers.TryFilter<Upstream>.Output) -> Bool) -> Publishers.TryFilter<Upstream> {
        let first = self.isIncluded
        return .init(upstream: upstream) { try first($0) && isIncluded($0) }
    }

    public func tryFilter(_ isIncluded: @escaping (Publishers.TryFilter<Upstream>.Output) throws -> Bool) -> Publishers.TryFilter<Upstream> {
        let first = self.isIncluded
        return .init(upstream: upstream) { try first($0) && isIncluded($0) }
    }
}

extension Publisher {
    /// Passes on the elements for which a closure returns true.
    public func filter(_ isIncluded: @escaping (Self.Output) -> Bool) -> Publishers.Filter<Self> {
        Publishers.Filter(upstream: self, isIncluded: isIncluded)
    }

    /// Passes on the elements for which a closure that can throw returns true.
    public func tryFilter(_ isIncluded: @escaping (Self.Output) throws -> Bool) -> Publishers.TryFilter<Self> {
        Publishers.TryFilter(upstream: self, isIncluded: isIncluded)
    }
}

/// What `filter` and `compactMap` subscribe to their upstream.
///
/// It keeps no state: it hands the upstream's subscriptions and completions to the downstream
/// unchanged, delivers the elements `transform` turns into a value, and hands back a demand of one
/// for each element it drops.
final class DroppingSubscriber<Input, Failure, Downstream>: Subscriber, CustomStringConvertible, CustomReflectable, CustomPlaygroundDisplayConvertible
where Failure: Error, Downstream: Subscriber, Downstream.Failure == Failure {
    private let name: String
    private let downstream: Downstream
    private let transform: (Input) -> Downstream.Input?

    init(name: String, downstream: Downstream, transform: @escaping (Input) -> Downstream.Input?) {
        self.name = name
        self.downstream = downstream
        self.transform = transform
    }

    func receive(subscription: any Subscription) {
        downstream.receive(subscription: subscription)
    }

    func receive(_ input: Input) -> Subscribers.Demand {
        guard let output = transform(input) else { return .max(1) }
        return downstream.receive(output)
    }

    func receive(completion: Subscribers.Completion<Failure>) {
        downstream.receive(completion: completion)
    }

    var description: String {
        name
    }

    var customMirror: Mirror {
        Mirror(self, children: [:])
    }

    var playgroundDescription: Any {
        description
    }
}

/// What `tryFilter`, `tryCompactMap`, `removeDuplicates`, and `tryRemoveDuplicates` subscribe to
/// their upstream; it is also the subscription their downstream receives.
///
/// `step` decides for each element, given the element published last when `keepsLast` is set,
/// whether it is published, dropped (a demand of one is handed back), or ends the stream (the
/// upstream is cancelled and the downstream fails). It accepts one subscription and cancels any
/// other; after a completion, a failure of `step`, or a `cancel()` it passes nothing on in either
/// direction. An element before the subscription, and a subscription after a completion that came
/// before it, stop the process, as the simulator does; such a completion alone passes nothing on.
/// `lock` guards `status` and `last`; `step` and the downstream are called
/// outside it.
final class DroppingSubscription<Input, Failure, Downstream>: Subscriber, Subscription, CustomStringConvertible, CustomReflectable, CustomPlaygroundDisplayConvertible
where Failure: Error, Downstream: Subscriber {
    enum Step {
        case publish(Downstream.Input)
        case drop
        case fail(Downstream.Failure)
    }

    private enum Status {
        case awaitingSubscription
        case completedBeforeSubscription
        case subscribed(any Subscription)
        case terminal
    }

    private let name: String
    private let keepsLast: Bool
    private let downstream: Downstream
    private let failure: (Failure) -> Downstream.Failure
    private let step: (Input, Input?) -> Step
    private let lock = CombineLock()
    private var status = Status.awaitingSubscription
    private var last: Input?

    init(name: String, keepsLast: Bool, downstream: Downstream, failure: @escaping (Failure) -> Downstream.Failure, step: @escaping (Input, Input?) -> Step) {
        self.name = name
        self.keepsLast = keepsLast
        self.downstream = downstream
        self.failure = failure
        self.step = step
    }

    func receive(subscription: any Subscription) {
        let current = lock.withLock { () -> Status in
            let current = status
            if case .awaitingSubscription = current { status = .subscribed(subscription) }
            return current
        }
        switch current {
        case .awaitingSubscription:
            break
        case .completedBeforeSubscription:
            preconditionFailure("\(name) received a subscription after a completion")
        case .subscribed, .terminal:
            subscription.cancel()
            return
        }
        downstream.receive(subscription: self)
    }

    func receive(_ input: Input) -> Subscribers.Demand {
        let (current, previous) = lock.withLock { (status, last) }
        switch current {
        case .awaitingSubscription, .completedBeforeSubscription:
            preconditionFailure("\(name) received a value before it received a subscription")
        case .terminal:
            return .none
        case .subscribed:
            break
        }
        switch step(input, previous) {
        case .publish(let output):
            if keepsLast {
                lock.withLock { last = input }
            }
            return downstream.receive(output)
        case .drop:
            return .max(1)
        case .fail(let error):
            if let subscription = end() {
                subscription.cancel()
                downstream.receive(completion: .failure(error))
            }
            return .none
        }
    }

    func receive(completion: Subscribers.Completion<Failure>) {
        let early = lock.withLock { () -> Bool in
            switch status {
            case .awaitingSubscription, .completedBeforeSubscription:
                status = .completedBeforeSubscription
                return true
            case .subscribed, .terminal:
                return false
            }
        }
        guard !early, end() != nil else { return }
        switch completion {
        case .finished:
            downstream.receive(completion: .finished)
        case .failure(let error):
            downstream.receive(completion: .failure(failure(error)))
        }
    }

    func request(_ demand: Subscribers.Demand) {
        let current = lock.withLock { status }
        guard case .subscribed(let subscription) = current else { return }
        subscription.request(demand)
    }

    func cancel() {
        end()?.cancel()
    }

    /// Makes the status terminal and returns the upstream's subscription if it was subscribed.
    @discardableResult
    private func end() -> (any Subscription)? {
        lock.withLock { () -> (any Subscription)? in
            let ended = status
            status = .terminal
            guard case .subscribed(let subscription) = ended else { return nil }
            return subscription
        }
    }

    var description: String {
        name
    }

    var customMirror: Mirror {
        guard keepsLast else { return Mirror(self, children: ["downstream": downstream]) }
        let last = lock.withLock { self.last }
        return Mirror(self, children: ["downstream": downstream, "last": last as Any])
    }

    var playgroundDescription: Any {
        description
    }
}
