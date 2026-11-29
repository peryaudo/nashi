// SPDX-License-Identifier: Apache-2.0

/// A publisher that produces one value and then finishes, or fails.
///
/// The closure given to the initializer runs once, inside the initializer, and is not kept. The
/// first call of the promise settles the future; later calls are ignored. Every subscriber, before
/// or after the settlement, receives that one result: a success once it has requested anything,
/// a failure at once.
public final class Future<Output, Failure>: Publisher where Failure: Error {
    public typealias Promise = (Result<Output, Failure>) -> Void

    private let lock = CombineLock()
    private var result: Result<Output, Failure>?
    private var conduits: [any FutureConduit<Output, Failure>] = []

    public init(_ attemptToFulfill: @escaping (@escaping Promise) -> Void) {
        attemptToFulfill { result in
            self.fulfil(result)
        }
    }

    public func receive<S>(subscriber: S) where S: Subscriber, Output == S.Input, Failure == S.Failure {
        let conduit = Inner(parent: self, downstream: subscriber)
        let settled: Result<Output, Failure>? = lock.withLock {
            if result == nil {
                conduits.append(conduit)
            }
            return result
        }
        subscriber.receive(subscription: conduit)
        if let settled {
            conduit.settle(settled)
        }
        conduit.start()
    }

    private func fulfil(_ result: Result<Output, Failure>) {
        let waiting: [any FutureConduit<Output, Failure>]? = lock.withLock {
            guard self.result == nil else { return nil }
            self.result = result
            let waiting = conduits
            conduits = []
            return waiting
        }
        for conduit in waiting ?? [] {
            conduit.settle(result)
        }
    }

    private func remove(_ conduit: AnyObject) {
        lock.withLock {
            conduits.removeAll { $0 === conduit }
        }
    }

    /// The subscription of one subscriber. It delivers the result once the subscriber has it in
    /// hand (after `receive(subscription:)` returned) and, for a success, has requested something;
    /// it lets go of the future and the subscriber on delivery and on cancel.
    private final class Inner<Downstream>: FutureConduit, Subscription, CustomStringConvertible, CustomReflectable, CustomPlaygroundDisplayConvertible
    where Downstream: Subscriber, Downstream.Input == Output, Downstream.Failure == Failure {
        private let lock = CombineLock()
        private var parent: Future?
        private var downstream: Downstream?
        private var hasAnyDemand = false
        private var started = false
        private var result: Result<Output, Failure>?

        init(parent: Future, downstream: Downstream) {
            self.parent = parent
            self.downstream = downstream
        }

        func settle(_ result: Result<Output, Failure>) {
            lock.withLock { self.result = result }
            deliverIfReady()
        }

        func start() {
            lock.withLock { started = true }
            deliverIfReady()
        }

        func request(_ demand: Subscribers.Demand) {
            precondition(demand > 0, "Future: a subscription request must be for at least one value")
            lock.withLock { hasAnyDemand = true }
            deliverIfReady()
        }

        func cancel() {
            let parent: Future? = lock.withLock {
                let parent = self.parent
                self.parent = nil
                downstream = nil
                return parent
            }
            parent?.remove(self)
        }

        private func deliverIfReady() {
            let ready: (Downstream, Result<Output, Failure>)? = lock.withLock {
                guard started, let downstream, let result else { return nil }
                if case .success = result, !hasAnyDemand { return nil }
                self.downstream = nil
                parent = nil
                return (downstream, result)
            }
            guard let (downstream, result) = ready else { return }
            switch result {
            case .success(let value):
                _ = downstream.receive(value)
                downstream.receive(completion: .finished)
            case .failure(let error):
                downstream.receive(completion: .failure(error))
            }
        }

        var description: String {
            "Future"
        }

        var customMirror: Mirror {
            lock.withLock {
                Mirror(self, children: [
                    ("parent", parent as Any),
                    ("downstream", downstream as Any),
                    ("hasAnyDemand", hasAnyDemand),
                    ("subject", parent as Any),
                ])
            }
        }

        var playgroundDescription: Any {
            description
        }
    }
}

extension Future where Failure == Never {
    public final var value: Output {
        get async {
            let handed = await withCheckedContinuation { (continuation: CheckedContinuation<Handed<Output>, Never>) in
                subscribe(ValueSubscriber { result in
                    switch result {
                    case .success(let value):
                        continuation.resume(returning: Handed(value))
                    }
                })
            }
            return handed.value
        }
    }
}

extension Future {
    public final var value: Output {
        get async throws {
            let handed = try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Handed<Output>, any Error>) in
                subscribe(ValueSubscriber { result in
                    continuation.resume(with: result.map(Handed.init).mapError { $0 as any Error })
                })
            }
            return handed.value
        }
    }
}

/// Carries the value from the thread that kept the promise to the awaiting task, as a completion
/// handler would; the future hands it over once and keeps no reference to it.
private struct Handed<Value>: @unchecked Sendable {
    let value: Value

    init(_ value: Value) {
        self.value = value
    }
}

/// What a future needs of a subscription it handed over, whatever the subscriber's type.
private protocol FutureConduit<Output, Failure>: AnyObject {
    associatedtype Output
    associatedtype Failure: Error

    func settle(_ result: Result<Output, Failure>)
}

/// The subscriber behind `Future.value`: it asks for everything and hands the one result on.
private final class ValueSubscriber<Input, Failure>: Subscriber where Failure: Error {
    private let resume: (Result<Input, Failure>) -> Void

    init(_ resume: @escaping (Result<Input, Failure>) -> Void) {
        self.resume = resume
    }

    func receive(subscription: any Subscription) {
        subscription.request(.unlimited)
    }

    func receive(_ input: Input) -> Subscribers.Demand {
        resume(.success(input))
        return .none
    }

    func receive(completion: Subscribers.Completion<Failure>) {
        if case .failure(let error) = completion {
            resume(.failure(error))
        }
    }
}
