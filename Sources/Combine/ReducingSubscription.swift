// SPDX-License-Identifier: Apache-2.0

/// How a reducing operator folds one element into what it has gathered.
enum ReducingFold<Input, State, Failure> where Failure: Error {
    /// A step that calls a closure of the user, so it runs outside the lock: it gets the state as it
    /// stood when the element arrived and returns the next state and whether the result is decided.
    case closure((State?, Input) throws(Failure) -> (state: State?, decided: Bool))
    /// A step that calls no code of the user and changes the state in place under the lock.
    case inPlace((inout State?, Input) -> Void)
}

/// What a reducing operator (`collect()`, `reduce`, `count()`, the comparisons, `contains`, and
/// `allSatisfy`, with their `try` forms) subscribes to its upstream; it is also the subscription
/// its downstream receives.
///
/// Once the downstream has the subscription it asks the upstream for an unlimited number, and it
/// passes no request of the downstream on. Every element is folded into `state` and the upstream
/// is handed back no demand. When the upstream finishes, or a fold decides the result early (which
/// also cancels the upstream), `result` of the state is published with the end if the downstream
/// has requested anything, and otherwise at its first request. A failure of the upstream, or an
/// error a fold throws (after the upstream is cancelled), is passed on at once. Nothing reaches the
/// downstream before the upstream handed over a subscription or after the operator ended, except
/// the delivery of a fold that decided the result while running; the undecided state a fold
/// returns after the operator ended while it ran is dropped. A `cancel()` ends the operator and
/// cancels a live upstream; one that comes after the operator ended reaches nothing, so a result
/// that waits for a request is still published at that request. `lock` guards `status`, `state`,
/// `requested`, and `pending`.
final class ReducingSubscription<Input, UpstreamFailure, State, Downstream>: Subscriber, Subscription, CustomStringConvertible, CustomReflectable, CustomPlaygroundDisplayConvertible
where UpstreamFailure: Error, Downstream: Subscriber {
    typealias Failure = UpstreamFailure

    private let name: String
    private let downstream: Downstream
    private let initial: State?
    private let fold: ReducingFold<Input, State, Downstream.Failure>
    private let result: (State?) -> Downstream.Input?
    private let failure: (UpstreamFailure) -> Downstream.Failure
    private let summary: ((State?) -> [(String, Any)])?
    private let lock = CombineLock()
    private var status = SubscriptionStatus.awaitingSubscription
    private var state: State?
    /// Whether the downstream has requested more than none.
    private var requested = false
    /// Whether the result is decided and waits for a request of the downstream.
    private var pending = false

    /// `summary` gives the children of the mirror in place of the default ones.
    init(name: String, downstream: Downstream, initial: State?, fold: ReducingFold<Input, State, Downstream.Failure>, result: @escaping (State?) -> Downstream.Input?, failure: @escaping (UpstreamFailure) -> Downstream.Failure, summary: ((State?) -> [(String, Any)])? = nil) {
        self.name = name
        self.downstream = downstream
        self.initial = initial
        self.state = initial
        self.fold = fold
        self.result = result
        self.failure = failure
        self.summary = summary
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
        switch fold {
        case .inPlace(let absorb):
            lock.withLock {
                guard case .subscribed = status else { return }
                absorb(&state, input)
            }
        case .closure(let step):
            let (upstream, current) = lock.withLock { () -> ((any Subscription)?, State?) in
                guard case .subscribed(let upstream) = status else { return (nil, nil) }
                return (upstream, state)
            }
            guard let upstream else { return .none }
            do {
                let next = try step(current, input)
                lock.withLock {
                    if next.decided {
                        state = next.state
                    } else if case .subscribed = status {
                        state = next.state
                    }
                }
                if next.decided {
                    decide(upstream)
                }
            } catch {
                lock.withLock { status = .terminal }
                upstream.cancel()
                downstream.receive(completion: .failure(error))
            }
        }
        return .none
    }

    func receive(completion: Subscribers.Completion<UpstreamFailure>) {
        let delivers = lock.withLock { () -> Bool? in
            guard case .subscribed = status else { return nil }
            status = .terminal
            guard case .finished = completion else { return false }
            if !requested {
                pending = true
            }
            return requested
        }
        guard let delivers else { return }
        switch completion {
        case .finished:
            if delivers {
                deliver()
            }
        case .failure(let error):
            downstream.receive(completion: .failure(failure(error)))
        }
    }

    func request(_ demand: Subscribers.Demand) {
        guard demand > 0 else { return }
        let delivers = lock.withLock { () -> Bool in
            if pending {
                pending = false
                return true
            }
            if case .subscribed = status {
                requested = true
            }
            return false
        }
        if delivers {
            deliver()
        }
    }

    func cancel() {
        let ended = lock.withLock { () -> SubscriptionStatus in
            let ended = status
            status = .terminal
            return ended
        }
        if case .subscribed(let upstream) = ended {
            upstream.cancel()
        }
    }

    /// Ends the operator because a fold decided the result: cancels `upstream` and publishes the
    /// result now or at the first request.
    private func decide(_ upstream: any Subscription) {
        let delivers = lock.withLock { () -> Bool in
            status = .terminal
            if !requested {
                pending = true
            }
            return requested
        }
        upstream.cancel()
        if delivers {
            deliver()
        }
    }

    private func deliver() {
        if let value = lock.withLock({ result(state) }) {
            _ = downstream.receive(value)
        }
        downstream.receive(completion: .finished)
    }

    var description: String {
        name
    }

    var customMirror: Mirror {
        let (status, state) = lock.withLock { (self.status, self.state) }
        if let summary {
            return Mirror(self, children: summary(state).map { (label: $0.0, value: $0.1) })
        }
        let children: [(label: String?, value: Any)] = [
            ("downstream", downstream),
            ("result", state as Any),
            ("initial", initial as Any),
            ("status", status),
        ]
        return Mirror(self, children: children)
    }

    var playgroundDescription: Any {
        description
    }
}
