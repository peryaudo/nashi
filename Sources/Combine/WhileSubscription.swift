// SPDX-License-Identifier: Apache-2.0

/// What `drop(while:)`, `tryDrop(while:)`, `prefix(while:)`, and `tryPrefix(while:)` subscribe to
/// their upstream; it is also the subscription their downstream receives, once the upstream handed
/// one over.
///
/// The requests of the downstream are passed on, and elements are delivered whatever was
/// requested. In `.drop` mode the elements are dropped, with a demand of one handed back, until
/// `predicate` first returns false; that element and all later ones are passed on without asking
/// `predicate` again. In `.prefix` mode the elements are passed on while `predicate` returns true;
/// the first false cancels the upstream and finishes the downstream. When `predicate` fails, the
/// upstream is cancelled and the downstream fails. It accepts one subscription and cancels any
/// other; after a completion, a failure of `predicate`, or a `cancel()` it passes nothing on in
/// either direction, except that an element whose `predicate` was already running is still handled
/// by the answer `predicate` gives. In `.drop` mode an element or a completion before the
/// subscription is ignored; in `.prefix` mode it stops the process, as the simulator does. `lock`
/// guards `status` and `dropping`; `predicate` and the downstream are called outside it.
final class WhileSubscription<Input, UpstreamFailure, Downstream>: Subscriber, Subscription, CustomStringConvertible, CustomReflectable, CustomPlaygroundDisplayConvertible
where UpstreamFailure: Error, Downstream: Subscriber, Downstream.Input == Input {
    typealias Failure = UpstreamFailure

    enum Mode {
        case drop
        case prefix
    }

    private let name: String
    private let mode: Mode
    private let downstream: Downstream
    private let predicate: (Input) -> Result<Bool, Downstream.Failure>
    private let failure: (UpstreamFailure) -> Downstream.Failure
    private let lock = CombineLock()
    private var status = SubscriptionStatus.awaitingSubscription
    private var dropping = true

    init(name: String, mode: Mode, downstream: Downstream, failure: @escaping (UpstreamFailure) -> Downstream.Failure, predicate: @escaping (Input) -> Result<Bool, Downstream.Failure>) {
        self.name = name
        self.mode = mode
        self.downstream = downstream
        self.failure = failure
        self.predicate = predicate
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
        let (current, asks) = lock.withLock { (status, dropping) }
        switch current {
        case .awaitingSubscription:
            guard case .drop = mode else {
                preconditionFailure("\(name) received a value before it received a subscription")
            }
            return .none
        case .terminal:
            return .none
        case .subscribed:
            break
        }
        if case .drop = mode, !asks {
            return downstream.receive(input)
        }
        switch predicate(input) {
        case .success(let answer):
            switch mode {
            case .drop:
                if answer {
                    return .max(1)
                }
                lock.withLock { dropping = false }
                return downstream.receive(input)
            case .prefix:
                if answer {
                    return downstream.receive(input)
                }
                if let upstream = end() {
                    upstream.cancel()
                    downstream.receive(completion: .finished)
                }
                return .none
            }
        case .failure(let error):
            if let upstream = end() {
                upstream.cancel()
                downstream.receive(completion: .failure(error))
            }
            return .none
        }
    }

    func receive(completion: Subscribers.Completion<UpstreamFailure>) {
        let current = lock.withLock { status }
        if case .awaitingSubscription = current {
            guard case .drop = mode else {
                preconditionFailure("\(name) received a completion before it received a subscription")
            }
            return
        }
        guard end() != nil else { return }
        switch completion {
        case .finished:
            downstream.receive(completion: .finished)
        case .failure(let error):
            downstream.receive(completion: .failure(failure(error)))
        }
    }

    func request(_ demand: Subscribers.Demand) {
        let current = lock.withLock { status }
        guard case .subscribed(let upstream) = current else { return }
        upstream.request(demand)
    }

    func cancel() {
        end()?.cancel()
    }

    /// Makes the status terminal and returns the upstream's subscription if it was subscribed.
    private func end() -> (any Subscription)? {
        lock.withLock { () -> (any Subscription)? in
            guard case .subscribed(let upstream) = status else { return nil }
            status = .terminal
            return upstream
        }
    }

    var description: String {
        name
    }

    var customMirror: Mirror {
        switch mode {
        case .drop:
            return Mirror(self, children: [:])
        case .prefix:
            return Mirror(self, children: ["downstream": downstream])
        }
    }

    var playgroundDescription: Any {
        description
    }
}
