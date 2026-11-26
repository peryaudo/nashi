// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether two subscribers of one property get subscriptions with different identifiers.
import Combine
import ProbeKit

func probe_Combine_Published_publisher_subscription_identifiers_distinct(_ r: Recorder) {
    final class Log {
        var events: [String] = []
    }
    final class Sub<Input>: Subscriber {
        typealias Failure = Never
        let log: Log
        let initial: Subscribers.Demand?
        let each: Subscribers.Demand
        var subscription: (any Subscription)?
        var onValue: ((Input) -> Void)?
        init(_ log: Log, initial: Subscribers.Demand? = .unlimited, each: Subscribers.Demand = .none) {
            self.log = log
            self.initial = initial
            self.each = each
        }
        func receive(subscription: any Subscription) {
            log.events.append("subscription")
            self.subscription = subscription
            if let initial { subscription.request(initial) }
        }
        func receive(_ input: Input) -> Subscribers.Demand {
            log.events.append("value \(input)")
            onValue?(input)
            return each
        }
        func receive(completion: Subscribers.Completion<Never>) {
            log.events.append("finished")
        }
    }
    final class Model {
        @Published var number: Int
        init(_ number: Int) {
            self.number = number
        }
    }
    let log = Log()
    let model = Model(1)
    let first = Sub<Int>(log)
    let second = Sub<Int>(log)
    model.$number.subscribe(first)
    model.$number.subscribe(second)
    let one = first.subscription?.combineIdentifier
    let two = second.subscription?.combineIdentifier
    r.record("both present", one != nil && two != nil)
    r.record("distinct", one != two)
}
