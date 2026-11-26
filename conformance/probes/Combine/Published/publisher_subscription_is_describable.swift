// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether the subscription the $ publisher hands over has a text, a mirror, and a playground description of its own.
import Combine
import ProbeKit

func probe_Combine_Published_publisher_subscription_is_describable(_ r: Recorder) {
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
    let subscriber = Sub<Int>(log)
    model.$number.subscribe(subscriber)
    r.record("has subscription", subscriber.subscription != nil)
    r.record("CustomStringConvertible", subscriber.subscription.map { $0 is any CustomStringConvertible } ?? false)
    r.record("CustomReflectable", subscriber.subscription.map { $0 is any CustomReflectable } ?? false)
    r.record("CustomPlaygroundDisplayConvertible", subscriber.subscription.map { $0 is any CustomPlaygroundDisplayConvertible } ?? false)
}
