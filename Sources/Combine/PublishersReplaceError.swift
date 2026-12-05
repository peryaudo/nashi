// SPDX-License-Identifier: Apache-2.0

extension Publishers {
    /// A publisher that publishes one element and finishes in place of a failure of its upstream.
    public struct ReplaceError<Upstream>: Publisher where Upstream: Publisher {
        public typealias Output = Upstream.Output

        public typealias Failure = Never

        public let upstream: Upstream

        public let output: Publishers.ReplaceError<Upstream>.Output

        public init(upstream: Upstream, output: Publishers.ReplaceError<Upstream>.Output) {
            self.upstream = upstream
            self.output = output
        }

        public func receive<S>(subscriber: S) where S: Subscriber, Upstream.Output == S.Input, S.Failure == Never {
            upstream.subscribe(ReplaceErrorSubscription<Upstream.Output, Upstream.Failure, S>(downstream: subscriber, output: output))
        }
    }
}

extension Publishers.ReplaceError: Equatable where Upstream: Equatable, Upstream.Output: Equatable {
    public static func == (lhs: Publishers.ReplaceError<Upstream>, rhs: Publishers.ReplaceError<Upstream>) -> Bool {
        lhs.upstream == rhs.upstream && lhs.output == rhs.output
    }
}

extension Publisher {
    /// Publishes an element and finishes in place of a failure.
    public func replaceError(with output: Self.Output) -> Publishers.ReplaceError<Self> {
        Publishers.ReplaceError(upstream: self, output: output)
    }
}

/// What `replaceError(with:)` subscribes to its upstream; it is also the subscription its
/// downstream receives.
///
/// It passes requests on and counts the demand the downstream has outstanding: what it requested
/// and returned from `receive(_:)`, less what it was given, the replacement included. When the
/// upstream fails, it publishes `output` and finishes at once if that demand is above zero, and
/// otherwise at every later request, which a `cancel()` in between does not prevent; a request
/// made while that delivery is under way delivers nothing more. An element that arrives while
/// subscribed, before any completion or `cancel()`, with that demand at zero stops the process
/// (E2 of the spec memo), and so does the first request after an element that arrived while a
/// failure was held and not yet replaced. `lock` guards every stored variable.
final class ReplaceErrorSubscription<Input, Failure, Downstream>: Subscriber, Subscription, CustomStringConvertible, CustomReflectable, CustomPlaygroundDisplayConvertible
where Failure: Error, Downstream: Subscriber, Downstream.Input == Input, Downstream.Failure == Never {
    private enum Status {
        case awaitingSubscription
        case subscribed(any Subscription)
        case failedWithoutDemand
        case replacing
        case terminal
    }

    /// What a completion of the upstream leads to.
    private enum Outcome {
        case ignore, finish, replace
    }

    private let downstream: Downstream
    private let output: Input
    private let lock = CombineLock()
    private var status = Status.awaitingSubscription
    private var demand = Subscribers.Demand.none
    private var cancelled = false
    private var replaced = false
    private var elementWhileHeld = false

    init(downstream: Downstream, output: Input) {
        self.downstream = downstream
        self.output = output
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
        let passes = lock.withLock { () -> Bool in
            guard !cancelled else { return false }
            switch status {
            case .subscribed:
                precondition(demand > 0, "ReplaceError: upstream element without demand (E2)")
                demand -= 1
                return true
            case .failedWithoutDemand:
                if !replaced { elementWhileHeld = true }
                return false
            case .awaitingSubscription, .replacing, .terminal:
                return false
            }
        }
        guard passes else { return .none }
        let more = downstream.receive(input)
        lock.withLock { demand += more }
        return more
    }

    func receive(completion: Subscribers.Completion<Failure>) {
        let outcome = lock.withLock { () -> Outcome in
            guard case .subscribed = status else { return .ignore }
            if case .finished = completion {
                status = .terminal
                return .finish
            }
            guard demand > 0 else {
                status = .failedWithoutDemand
                return .ignore
            }
            status = .terminal
            return .replace
        }
        switch outcome {
        case .ignore:
            return
        case .finish:
            downstream.receive(completion: .finished)
        case .replace:
            deliverReplacement()
        }
    }

    func request(_ demand: Subscribers.Demand) {
        let current = lock.withLock { () -> Status in
            let current = status
            switch current {
            case .awaitingSubscription:
                return current
            case .failedWithoutDemand:
                precondition(!elementWhileHeld, "ReplaceError: request after an upstream element while a failure was held (E2)")
                status = .replacing
                replaced = true
            case .subscribed, .replacing, .terminal:
                break
            }
            self.demand += demand
            return current
        }
        switch current {
        case .subscribed(let upstream):
            upstream.request(demand)
        case .failedWithoutDemand:
            deliverReplacement()
            lock.withLock { status = .failedWithoutDemand }
        case .replacing, .awaitingSubscription, .terminal:
            return
        }
    }

    func cancel() {
        let ended = lock.withLock { () -> Status in
            let ended = status
            cancelled = true
            switch ended {
            case .failedWithoutDemand, .replacing:
                return ended
            case .awaitingSubscription, .subscribed, .terminal:
                break
            }
            status = .terminal
            return ended
        }
        if case .subscribed(let upstream) = ended {
            upstream.cancel()
        }
    }

    /// Delivers `output` and the end, counting the replacement against the outstanding demand.
    private func deliverReplacement() {
        lock.withLock {
            if demand > 0 { demand -= 1 }
        }
        let more = downstream.receive(output)
        lock.withLock { demand += more }
        downstream.receive(completion: .finished)
    }

    var description: String {
        "ReplaceError"
    }

    var customMirror: Mirror {
        Mirror(self, children: [:])
    }

    var playgroundDescription: Any {
        description
    }
}
