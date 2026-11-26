// SPDX-License-Identifier: Apache-2.0
// AnyPublishers of different publishers share one type and each delivers what its publisher does.
import Combine
import ProbeKit

func probe_Combine_Subjects_any_publisher_heterogeneous_array(_ r: Recorder) {
    final class Log {
        var events: [String] = []
    }
    final class Sub<Input, Failure: Error>: Subscriber {
        let log: Log
        let initial: Subscribers.Demand?
        let each: Subscribers.Demand
        var subscription: (any Subscription)?
        var onSubscription: ((any Subscription) -> Void)?
        var onValue: ((Input) -> Void)?
        init(_ log: Log, initial: Subscribers.Demand? = .unlimited, each: Subscribers.Demand = .none) {
            self.log = log
            self.initial = initial
            self.each = each
        }
        func receive(subscription: any Subscription) {
            log.events.append("subscription")
            self.subscription = subscription
            onSubscription?(subscription)
            if let initial { subscription.request(initial) }
        }
        func receive(_ input: Input) -> Subscribers.Demand {
            log.events.append("value \(input)")
            onValue?(input)
            return each
        }
        func receive(completion: Subscribers.Completion<Failure>) {
            switch completion {
            case .finished: log.events.append("finished")
            case .failure(let error): log.events.append("failure \(error)")
            }
        }
    }
    let log = Log()
    let subject = CurrentValueSubject<Int, Never>(0)
    let publishers: [AnyPublisher<Int, Never>] = [
        AnyPublisher(Just<Int>(1)),
        AnyPublisher(Empty<Int, Never>()),
        AnyPublisher(subject),
    ]
    for publisher in publishers {
        publisher.subscribe(Sub<Int, Never>(log))
    }
    r.record("events", log.events)
}
