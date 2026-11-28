// SPDX-License-Identifier: Apache-2.0

/// What one element does to the value a `ReduceProducer` accumulates.
enum ReduceStep<Failure: Error> {
    /// Keep accumulating.
    case `continue`
    /// The value is final: cancel the upstream and publish it.
    case finish
    /// End with this failure: cancel the upstream and pass it on.
    case fail(Failure)
}

/// What the reducing operators (`collect()`, `reduce`, `count()`, `min`, `max`, `contains`,
/// `allSatisfy`, and their `try` forms) subscribe to their upstream; it is also the subscription
/// their downstream receives.
///
/// Once the downstream has the subscription it asks the upstream for an unlimited demand and never
/// passes a request of the downstream on. `step` folds each element into `result`; the value, if
/// there is one, is published with the end when the upstream finishes or a step finishes early, at
/// once if the downstream has requested anything and otherwise at its first request. A failure of
/// the upstream or of a step is passed on at once. `lock` guards `status`, `result`, `requested`,
/// and `pending`; `step` runs outside it, as the upstream sends one element at a time.
final class ReduceProducer<Input, UpstreamFailure, Downstream>: Subscriber, Subscription, CustomStringConvertible, CustomReflectable, CustomPlaygroundDisplayConvertible
where UpstreamFailure: Error, Downstream: Subscriber {
    typealias Output = Downstream.Input
    typealias Failure = UpstreamFailure

    /// The children the mirror shows.
    enum MirrorShape {
        case standard
        case count((Output?) -> Int)
    }

    private enum Status {
        case awaitingSubscription
        case subscribed(any Subscription)
        case terminal
    }

    private let name: String
    private let downstream: Downstream
    private let initial: Output?
    private let mirrorShape: MirrorShape
    private let step: (inout Output?, Input) -> ReduceStep<Downstream.Failure>
    private let convertFailure: (UpstreamFailure) -> Downstream.Failure
    private let lock = CombineLock()
    private var status = Status.awaitingSubscription
    private var result: Output?
    private var requested = false
    private var pending = false

    init(name: String,
         downstream: Downstream,
         initial: Output?,
         mirrorShape: MirrorShape = .standard,
         convertFailure: @escaping (UpstreamFailure) -> Downstream.Failure,
         step: @escaping (inout Output?, Input) -> ReduceStep<Downstream.Failure>) {
        self.name = name
        self.downstream = downstream
        self.initial = initial
        self.result = initial
        self.mirrorShape = mirrorShape
        self.convertFailure = convertFailure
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
        guard var accumulated = lock.withLock({ () -> Output?? in
            guard case .subscribed = status else { return nil }
            let taken = result
            result = nil
            return .some(taken)
        }) else { return .none }
        let outcome = step(&accumulated, input)
        let upstream = lock.withLock { () -> (any Subscription)? in
            result = accumulated
            switch outcome {
            case .continue:
                return nil
            case .finish, .fail:
                guard case .subscribed(let upstream) = status else { return nil }
                status = .terminal
                return upstream
            }
        }
        switch outcome {
        case .continue:
            break
        case .finish:
            guard let upstream else { break }
            upstream.cancel()
            finish()
        case .fail(let error):
            guard let upstream else { break }
            upstream.cancel()
            downstream.receive(completion: .failure(error))
        }
        return .none
    }

    func receive(completion: Subscribers.Completion<UpstreamFailure>) {
        let ends = lock.withLock { () -> Bool in
            guard case .subscribed = status else { return false }
            status = .terminal
            return true
        }
        guard ends else { return }
        switch completion {
        case .finished:
            finish()
        case .failure(let error):
            downstream.receive(completion: .failure(convertFailure(error)))
        }
    }

    func request(_ demand: Subscribers.Demand) {
        let deliver = lock.withLock { () -> Bool in
            guard demand > 0 else { return false }
            requested = true
            guard pending else { return false }
            pending = false
            return true
        }
        if deliver {
            deliverResult()
        }
    }

    func cancel() {
        let upstream = lock.withLock { () -> (any Subscription)? in
            pending = false
            guard case .subscribed(let upstream) = status else { return nil }
            status = .terminal
            return upstream
        }
        upstream?.cancel()
    }

    /// Publishes the result now if the downstream has requested anything, and otherwise at its
    /// first request.
    private func finish() {
        let now = lock.withLock { () -> Bool in
            guard requested else {
                pending = true
                return false
            }
            return true
        }
        if now {
            deliverResult()
        }
    }

    private func deliverResult() {
        if let value = lock.withLock({ result }) {
            _ = downstream.receive(value)
        }
        downstream.receive(completion: .finished)
    }

    var description: String {
        name
    }

    var customMirror: Mirror {
        let (result, status) = lock.withLock { (self.result, self.status) }
        switch mirrorShape {
        case .standard:
            let statusText: String
            switch status {
            case .awaitingSubscription: statusText = "awaitingSubscription"
            case .subscribed: statusText = "subscribed"
            case .terminal: statusText = "terminal"
            }
            return Mirror(self, children: ["downstream": downstream, "result": result as Any, "initial": initial as Any, "status": statusText])
        case .count(let count):
            return Mirror(self, children: ["count": count(result)])
        }
    }

    var playgroundDescription: Any {
        description
    }
}
