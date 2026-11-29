// SPDX-License-Identifier: Apache-2.0

/// The subscriber behind the iterators of `AsyncPublisher` and `AsyncThrowingPublisher`.
///
/// It is subscribed when the iterator is made, asks the upstream for one element per call of
/// `next()`, and hands each element, the end, or a failure to the call that is waiting. A failure
/// that arrives while nobody waits is kept for the next call; after the end, a failure, or a
/// cancellation every call returns `nil`.
final class AsyncValuesSubscriber<Input, Failure: Error>: Subscriber, Cancellable, @unchecked Sendable {
    enum State {
        case awaitingSubscription
        case subscribed(any Subscription)
        case failed(Failure)
        case terminal
    }

    /// What one call of `next()` is answered with, carried across to the awaiting task.
    struct Delivery: @unchecked Sendable {
        let result: Result<Input?, Failure>
    }

    typealias Waiter = UnsafeContinuation<Delivery, Never>

    private let lock = CombineLock()
    private var pending: [Waiter] = []
    private var state: State = .awaitingSubscription
    private var pendingDemand: Subscribers.Demand = .none

    func receive(subscription: any Subscription) {
        let demand: Subscribers.Demand? = lock.withLock {
            guard case .awaitingSubscription = state else { return nil }
            state = .subscribed(subscription)
            let demand = pendingDemand
            pendingDemand = .none
            return demand
        }
        guard let demand else {
            subscription.cancel()
            return
        }
        if demand > 0 {
            subscription.request(demand)
        }
    }

    func receive(_ input: Input) -> Subscribers.Demand {
        let waiter: Waiter? = lock.withLock {
            switch state {
            case .failed, .terminal:
                return nil
            case .awaitingSubscription, .subscribed:
                precondition(!pending.isEmpty, "an iterator of a publisher's values received an element beyond its demand")
                if case .awaitingSubscription = state {
                    pendingDemand -= 1
                }
                return pending.removeFirst()
            }
        }
        waiter?.resume(returning: Delivery(result: .success(input)))
        return .none
    }

    func receive(completion: Subscribers.Completion<Failure>) {
        let waiters: [Waiter]? = lock.withLock {
            switch state {
            case .failed, .terminal:
                return nil
            case .awaitingSubscription, .subscribed:
                let waiters = pending
                pending = []
                pendingDemand = .none
                if case .failure(let error) = completion, waiters.isEmpty {
                    state = .failed(error)
                } else {
                    state = .terminal
                }
                return waiters
            }
        }
        guard var waiters, !waiters.isEmpty else { return }
        if case .failure(let error) = completion {
            waiters.removeFirst().resume(returning: Delivery(result: .failure(error)))
        }
        for waiter in waiters {
            waiter.resume(returning: Delivery(result: .success(nil)))
        }
    }

    func cancel() {
        let (subscription, waiters): ((any Subscription)?, [Waiter]) = lock.withLock {
            let subscription: (any Subscription)?
            switch state {
            case .failed, .terminal:
                return (nil, [])
            case .awaitingSubscription:
                subscription = nil
            case .subscribed(let current):
                subscription = current
            }
            state = .terminal
            pendingDemand = .none
            let waiters = pending
            pending = []
            return (subscription, waiters)
        }
        subscription?.cancel()
        for waiter in waiters {
            waiter.resume(returning: Delivery(result: .success(nil)))
        }
    }

    /// Waits for the next element; the cancellation of the calling task ends the sequence.
    func next() async -> Result<Input?, Failure> {
        let delivery = await withTaskCancellationHandler {
            await withUnsafeContinuation { (waiter: Waiter) in
                let (answer, subscription): (Delivery?, (any Subscription)?) = lock.withLock {
                    switch state {
                    case .terminal:
                        return (Delivery(result: .success(nil)), nil)
                    case .failed(let error):
                        state = .terminal
                        return (Delivery(result: .failure(error)), nil)
                    case .awaitingSubscription:
                        pending.append(waiter)
                        pendingDemand += 1
                        return (nil, nil)
                    case .subscribed(let current):
                        pending.append(waiter)
                        return (nil, current)
                    }
                }
                if let answer {
                    waiter.resume(returning: answer)
                } else {
                    subscription?.request(.max(1))
                }
            }
        } onCancel: {
            self.cancel()
        }
        return delivery.result
    }
}

/// Shared by every copy of one iterator; when the last copy goes away the upstream is cancelled.
final class AsyncValuesIteration<Input, Failure: Error>: @unchecked Sendable {
    let subscriber = AsyncValuesSubscriber<Input, Failure>()

    deinit {
        subscriber.cancel()
    }
}
