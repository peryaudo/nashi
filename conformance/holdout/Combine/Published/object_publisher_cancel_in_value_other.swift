// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: what a subscriber that cancels while it receives an element gets from later sends.
// The public set observes the same behavior with other inputs in object_publisher_cancel_in_value.
import Combine
import ProbeKit

func probe_Combine_Published_object_publisher_cancel_in_value_other(_ r: Recorder) {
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
    let log = Log()
    let publisher = ObservableObjectPublisher()
    let subscriber = Sub<Void>(log)
    subscriber.onValue = { [unowned subscriber] _ in
        subscriber.subscription?.cancel()
    }
    publisher.subscribe(subscriber)
    for _ in 0..<4 { publisher.send() }
    r.record("events", log.events)
}
