// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: what a subscriber of a PassthroughSubject that cancels while it receives a value receives afterwards.
// The public set observes the same behavior with other inputs in passthrough_cancel_in_value.
import Combine
import ProbeKit

func probe_Combine_Subjects_passthrough_cancel_in_value_other(_ r: Recorder) {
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
    let subject = PassthroughSubject<String, Never>()
    let subscriber = Sub<String, Never>(log)
    subscriber.onValue = { [weak subscriber] _ in subscriber?.subscription?.cancel() }
    subject.subscribe(subscriber)
    subject.send("a")
    subject.send("b")
    subject.send(completion: .finished)
    r.record("events", log.events)
}
