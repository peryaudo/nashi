// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether a CurrentValueSubject keeps a subscriber alive that nothing else holds.
// The public set observes the same behavior with other inputs in current_value_keeps_subscriber_alive.
import Combine
import ProbeKit

func probe_Combine_Subjects_current_value_keeps_subscriber_alive_other(_ r: Recorder) {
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
    let subject = CurrentValueSubject<String, Never>("z")
    weak var weakSubscriber: Sub<String, Never>?
    do {
        let subscriber = Sub<String, Never>(log)
        weakSubscriber = subscriber
        subject.subscribe(subscriber)
    }
    r.record("subscriber alive", weakSubscriber != nil)
    withExtendedLifetime(subject) {}
}
