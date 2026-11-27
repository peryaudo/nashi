// SPDX-License-Identifier: Apache-2.0

extension Publishers {
    /// A publisher that publishes one element in place of an upstream that finishes without an element.
    public struct ReplaceEmpty<Upstream>: Publisher where Upstream: Publisher {
        public typealias Output = Upstream.Output

        public typealias Failure = Upstream.Failure

        public let upstream: Upstream

        public let output: Publishers.ReplaceEmpty<Upstream>.Output

        public init(upstream: Upstream, output: Publishers.ReplaceEmpty<Upstream>.Output) {
            self.upstream = upstream
            self.output = output
        }

        public func receive<S>(subscriber: S) where S: Subscriber, Upstream.Failure == S.Failure, Upstream.Output == S.Input {
            upstream.subscribe(ReplaceEmptySubscription<Upstream.Output, Upstream.Failure, S>(downstream: subscriber, output: output))
        }
    }
}

extension Publishers.ReplaceEmpty: Equatable where Upstream: Equatable, Upstream.Output: Equatable {
    public static func == (lhs: Publishers.ReplaceEmpty<Upstream>, rhs: Publishers.ReplaceEmpty<Upstream>) -> Bool {
        lhs.upstream == rhs.upstream && lhs.output == rhs.output
    }
}

extension Publisher {
    /// Publishes an element in place of a stream that finishes without one.
    public func replaceEmpty(with output: Self.Output) -> Publishers.ReplaceEmpty<Self> {
        Publishers.ReplaceEmpty(upstream: self, output: output)
    }
}

/// What `replaceEmpty(with:)` subscribes to its upstream; it is also the subscription its
/// downstream receives.
///
/// Once the downstream has the subscription it asks the upstream for an unlimited demand of its
/// own, and it passes every request of the downstream on as well. When the upstream finishes
/// without an element, it publishes `output` and finishes if the downstream has requested
/// anything, and otherwise at each later request. `lock` guards `status`, `received`, and
/// `requested`.
final class ReplaceEmptySubscription<Input, Failure, Downstream>: Subscriber, Subscription, CustomStringConvertible, CustomReflectable, CustomPlaygroundDisplayConvertible
where Failure: Error, Downstream: Subscriber, Downstream.Input == Input, Downstream.Failure == Failure {
    private enum Status {
        case awaitingSubscription
        case subscribed(any Subscription)
        case finishedEmpty
        case terminal
    }

    /// What a completion of the upstream leads to.
    private enum Outcome {
        case ignore, pass, replace
    }

    private let downstream: Downstream
    private let output: Input
    private let lock = CombineLock()
    private var status = Status.awaitingSubscription
    private var received = false
    private var requested = false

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
        let current = lock.withLock { status }
        guard case .subscribed(let upstream) = current else { return }
        upstream.request(.unlimited)
    }

    func receive(_ input: Input) -> Subscribers.Demand {
        let passes = lock.withLock { () -> Bool in
            guard case .subscribed = status else { return false }
            received = true
            return true
        }
        guard passes else { return .none }
        return downstream.receive(input)
    }

    func receive(completion: Subscribers.Completion<Failure>) {
        let outcome = lock.withLock { () -> Outcome in
            guard case .subscribed = status else { return .ignore }
            if case .finished = completion, !received {
                guard requested else {
                    status = .finishedEmpty
                    return .ignore
                }
                status = .terminal
                return .replace
            }
            status = .terminal
            return .pass
        }
        switch outcome {
        case .ignore:
            return
        case .pass:
            downstream.receive(completion: completion)
        case .replace:
            deliverReplacement()
        }
    }

    func request(_ demand: Subscribers.Demand) {
        let current = lock.withLock { () -> Status in
            if case .subscribed = status {
                requested = true
            }
            return status
        }
        switch current {
        case .subscribed(let upstream):
            upstream.request(demand)
        case .finishedEmpty:
            deliverReplacement()
        case .awaitingSubscription, .terminal:
            return
        }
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

    private func deliverReplacement() {
        _ = downstream.receive(output)
        downstream.receive(completion: .finished)
    }

    var description: String {
        "ReplaceEmpty"
    }

    var customMirror: Mirror {
        Mirror(self, children: [:])
    }

    var playgroundDescription: Any {
        description
    }
}
