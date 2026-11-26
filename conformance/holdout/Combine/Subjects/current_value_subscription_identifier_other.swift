// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether a CurrentValueSubject gives each subscriber a subscription of its own, different from Subscriptions.empty and from the subject.
// The public set observes the same behavior with other inputs in current_value_subscription_identifier.
import Combine
import ProbeKit

func probe_Combine_Subjects_current_value_subscription_identifier_other(_ r: Recorder) {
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
    let first = Sub<String, Never>(log, initial: nil)
    let second = Sub<String, Never>(log, initial: nil)
    subject.subscribe(first)
    subject.subscribe(second)
    let one = first.subscription?.combineIdentifier
    let two = second.subscription?.combineIdentifier
    r.record("both have a subscription", one != nil && two != nil)
    r.record("the two differ", one != two)
    r.record("differs from Subscriptions.empty", one != Subscriptions.empty.combineIdentifier)
    r.record("differs from the subject", one != CombineIdentifier(subject))
}
