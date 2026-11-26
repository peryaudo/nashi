// SPDX-License-Identifier: Apache-2.0
// each subscriber of one property is served by its own demand.
import Combine
import ProbeKit

func probe_Combine_Published_publisher_independent_demands(_ r: Recorder) {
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
    let firstLog = Log()
    let secondLog = Log()
    let model = Model(1)
    model.$number.subscribe(Sub<Int>(firstLog, initial: .max(1)))
    model.$number.subscribe(Sub<Int>(secondLog, initial: .max(3)))
    model.number = 2
    model.number = 3
    model.number = 4
    r.record("first", firstLog.events)
    r.record("second", secondLog.events)
}
