// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: the child labels and display style of the mirror of the subscription the $ publisher hands over.
import Combine
import ProbeKit

func probe_Combine_Published_publisher_subscription_mirror(_ r: Recorder) {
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
    let mirror = subscriber.subscription.flatMap { ($0 as? any CustomReflectable)?.customMirror }
    r.record("has mirror", mirror != nil)
    r.record("labels", mirror.map { $0.children.map { $0.label ?? "<nil>" } } ?? [])
    r.record("displayStyle", mirror.flatMap { $0.displayStyle.map { "\($0)" } } ?? "nil")
}
