// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: what a subscriber that requests one element receives from what Optional.Publisher.output(in:) returns for a receiver that holds a value and a range from zero without an upper bound (B3).
import Combine
import ProbeKit

func probe_Combine_Sequence_optional_op_output_in_from_zero_request_one(_ r: Recorder) {
    final class Log {
        var events: [String] = []
    }
    final class Sub<Input>: Subscriber {
        typealias Failure = Never
        let log: Log
        let initial: Subscribers.Demand?
        var subscription: (any Subscription)?
        init(_ log: Log, initial: Subscribers.Demand?) {
            self.log = log
            self.initial = initial
        }
        func receive(subscription: any Subscription) {
            log.events.append("subscription")
            self.subscription = subscription
            if let initial { subscription.request(initial) }
        }
        func receive(_ input: Input) -> Subscribers.Demand {
            log.events.append("value \(input)")
            return .none
        }
        func receive(completion: Subscribers.Completion<Never>) {
            log.events.append("finished")
        }
    }
    let publisher: Optional<Int>.Publisher = Optional<Int>.Publisher(5).output(in: 0...)
    r.record("returned", true)
    let log = Log()
    let subscriber = Sub<Int>(log, initial: .max(1))
    publisher.subscribe(subscriber)
    withExtendedLifetime(subscriber) {
        r.record("events", log.events)
    }
}
