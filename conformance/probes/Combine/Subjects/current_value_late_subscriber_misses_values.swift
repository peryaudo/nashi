// SPDX-License-Identifier: Apache-2.0
// What a subscriber that attaches to a CurrentValueSubject between two values receives.
import Combine
import ProbeKit

func probe_Combine_Subjects_current_value_late_subscriber_misses_values(_ r: Recorder) {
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
    let early = Log()
    let late = Log()
    subject.subscribe(Sub<Int, Never>(early))
    subject.send(1)
    subject.subscribe(Sub<Int, Never>(late))
    subject.send(2)
    r.record("early", early.events)
    r.record("late", late.events)
    withExtendedLifetime(log) {}
}
