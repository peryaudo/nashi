// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether a subscriber that holds its subscription keeps a CurrentValueSubject alive, and what it receives when nothing else holds the subject.
import Combine
import ProbeKit

func probe_Combine_Subjects_current_value_release_while_subscribed(_ r: Recorder) {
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
    var subject: CurrentValueSubject<Int, Never>? = CurrentValueSubject<Int, Never>(0)
    weak var weakSubject: CurrentValueSubject<Int, Never>?
    weakSubject = subject
    let subscriber = Sub<Int, Never>(log)
    subject?.subscribe(subscriber)
    subject = nil
    r.record("subject alive", weakSubject != nil)
    r.record("events", log.events)
    withExtendedLifetime(subscriber) {}
}
