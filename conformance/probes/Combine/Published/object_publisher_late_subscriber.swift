// SPDX-License-Identifier: Apache-2.0
// a subscriber attached between two sends receives only the second.
import Combine
import ProbeKit

func probe_Combine_Published_object_publisher_late_subscriber(_ r: Recorder) {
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
    let firstLog = Log()
    let secondLog = Log()
    let publisher = ObservableObjectPublisher()
    publisher.subscribe(Sub<Void>(firstLog))
    publisher.send()
    publisher.subscribe(Sub<Void>(secondLog))
    publisher.send()
    r.record("first", firstLog.events)
    r.record("second", secondLog.events)
}
