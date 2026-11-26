// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: what a subscriber with unlimited demand that attaches to a CurrentValueSubject after a failure receives.
// The public set observes the same behavior with other inputs in current_value_subscribe_after_failure.
import Combine
import ProbeKit

func probe_Combine_Subjects_current_value_subscribe_after_failure_other(_ r: Recorder) {
    final class Log {
        var events: [String] = []
    }
    struct Failed: Error, Equatable {
        var code: Int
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
    let subject = CurrentValueSubject<String, Failed>("z")
    subject.send(completion: .failure(Failed(code: 9)))
    let subscriber = Sub<String, Failed>(log)
    subject.subscribe(subscriber)
    r.record("events", log.events)
}
