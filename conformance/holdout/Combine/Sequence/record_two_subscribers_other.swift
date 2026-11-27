// SPDX-License-Identifier: Apache-2.0
// Each subscriber of one record publisher receives every element and the completion.
// The public set observes the same behavior with other inputs in record_two_subscribers.
import Combine
import ProbeKit

func probe_Combine_Sequence_record_two_subscribers_other(_ r: Recorder) {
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
    let publisher = Record<String, Oops>(output: ["a", "b"], completion: .finished)
    let first = Log()
    let second = Log()
    attach(publisher, first)
    attach(publisher, second)
    r.record("first", first.events)
    r.record("second", second.events)
}
