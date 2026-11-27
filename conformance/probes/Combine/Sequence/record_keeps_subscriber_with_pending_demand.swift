// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: what keeps a subscriber of a record publisher alive while elements are left: the subscription, and whether anything else.
import Combine
import ProbeKit

func probe_Combine_Sequence_record_keeps_subscriber_with_pending_demand(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    final class Log {
        var events: [String] = []
    }
    final class Sub<Input, Failure: Error>: Subscriber {
        let log: Log
        let initial: Subscribers.Demand?
        let returned: Subscribers.Demand
        let cancelAt: Int?
        let cancelOnSubscription: Bool
        var subscription: (any Subscription)?
        var count = 0
        init(_ log: Log, initial: Subscribers.Demand? = .unlimited, returned: Subscribers.Demand = .none, cancelAt: Int? = nil, cancelOnSubscription: Bool = false) {
            self.log = log
            self.initial = initial
            self.returned = returned
            self.cancelAt = cancelAt
            self.cancelOnSubscription = cancelOnSubscription
        }
        func receive(subscription: any Subscription) {
            log.events.append("subscription")
            self.subscription = subscription
            if cancelOnSubscription { subscription.cancel() }
            if let initial { subscription.request(initial) }
        }
        func receive(_ input: Input) -> Subscribers.Demand {
            count += 1
            log.events.append("value \(input)")
            if cancelAt == count { subscription?.cancel() }
            return returned
        }
        func receive(completion: Subscribers.Completion<Failure>) {
            switch completion {
            case .finished: log.events.append("finished")
            case .failure(let error): log.events.append("failure \(error)")
            }
        }
    }
    @discardableResult
    func attach<P: Publisher>(_ publisher: P, _ log: Log, initial: Subscribers.Demand? = .unlimited, returned: Subscribers.Demand = .none, cancelAt: Int? = nil, cancelOnSubscription: Bool = false) -> Sub<P.Output, P.Failure> {
        let subscriber = Sub<P.Output, P.Failure>(log, initial: initial, returned: returned, cancelAt: cancelAt, cancelOnSubscription: cancelOnSubscription)
        publisher.subscribe(subscriber)
        return subscriber
    }
    func resultText<T, F: Error>(_ result: Result<T, F>) -> String {
        switch result {
        case .success(let value): return "success \(value)"
        case .failure(let error): return "failure \(error)"
        }
    }
    func completionText<F: Error>(_ completion: Subscribers.Completion<F>) -> String {
        switch completion {
        case .finished: return "finished"
        case .failure(let error): return "failure \(error)"
        }
    }
    final class Holder {
        var subscription: (any Subscription)?
        var events: [String] = []
    }
    final class Loose<Input, Failure: Error>: Subscriber {
        let holder: Holder
        let demand: Subscribers.Demand?
        init(_ holder: Holder, _ demand: Subscribers.Demand?) {
            self.holder = holder
            self.demand = demand
        }
        deinit {
            holder.events.append("subscriber deinit")
        }
        func receive(subscription: any Subscription) {
            holder.subscription = subscription
            if let demand { subscription.request(demand) }
        }
        func receive(_ input: Input) -> Subscribers.Demand {
            holder.events.append("value \(input)")
            return .none
        }
        func receive(completion: Subscribers.Completion<Failure>) {
            holder.events.append("completion")
        }
    }
    let holder = Holder()
    weak var weakSubscriber: Loose<Int, Oops>?
    do {
        let subscriber = Loose<Int, Oops>(holder, .max(1))
        weakSubscriber = subscriber
        Record<Int, Oops>(output: [1, 2, 3], completion: .finished).subscribe(subscriber)
    }
    r.record("subscriber alive while the subscription is referred to", weakSubscriber != nil)
    holder.subscription = nil
    r.record("subscriber alive without a reference to the subscription", weakSubscriber != nil)
    r.record("events", holder.events)
    withExtendedLifetime(holder) {}
}
