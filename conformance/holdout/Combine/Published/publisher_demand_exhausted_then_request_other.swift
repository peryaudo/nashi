// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether values set while the demand was used up are kept, dropped, or replaced by the latest for a later request.
// The public set observes the same behavior with other inputs in publisher_demand_exhausted_then_request.
import Combine
import ProbeKit

func probe_Combine_Published_publisher_demand_exhausted_then_request_other(_ r: Recorder) {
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
        @Published var number: String
        init(_ number: String) {
            self.number = number
        }
    }
    let log = Log()
    let model = Model("x")
    let subscriber = Sub<String>(log, initial: .max(1))
    model.$number.subscribe(subscriber)
    model.number = "y"
    model.number = "z"
    log.events.append("request")
    subscriber.subscription?.request(.max(2))
    r.record("events", log.events)
    model.number = "w"
    r.record("after one more set", log.events)
}
