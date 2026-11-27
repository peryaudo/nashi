// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: when a sequence publisher makes the iterator of its sequence and when it asks it for elements, relative to the requests of the subscriber.
// The public set observes the same behavior with other inputs in sequence_iterator_calls_with_demand.
import Combine
import ProbeKit

func probe_Combine_Sequence_sequence_iterator_calls_with_demand_other(_ r: Recorder) {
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
    struct Counting: Sequence {
        let log: Log
        let limit: Int
        struct Iterator: IteratorProtocol {
            let log: Log
            let limit: Int
            var current = 0
            mutating func next() -> Int? {
                current += 1
                log.events.append("next \(current)")
                return current <= limit ? current * 10 : nil
            }
        }
        func makeIterator() -> Iterator {
            log.events.append("makeIterator")
            return Iterator(log: log, limit: limit)
        }
    }
    let log = Log()
    let publisher = Publishers.Sequence<Counting, Never>(sequence: Counting(log: log, limit: 4))
    log.events.append("publisher made")
    let subscriber = attach(publisher, log, initial: nil)
    log.events.append("returned")
    subscriber.subscription?.request(.max(2))
    log.events.append("after the first request")
    subscriber.subscription?.request(.unlimited)
    r.record("events", log.events)
}
