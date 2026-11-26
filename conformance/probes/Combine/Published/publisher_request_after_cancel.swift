// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: what a request made after cancel() delivers, at once and on a later set.
import Combine
import ProbeKit

func probe_Combine_Published_publisher_request_after_cancel(_ r: Recorder) {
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
    let subscriber = Sub<Int>(log, initial: nil)
    model.$number.subscribe(subscriber)
    subscriber.subscription?.cancel()
    subscriber.subscription?.request(.max(1))
    r.record("after request", log.events)
    model.number = 2
    r.record("after set", log.events)
}
