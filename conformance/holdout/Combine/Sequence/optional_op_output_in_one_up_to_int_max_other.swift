// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: what Optional.Publisher.output(in:) gives for the half-open range from one up to the greatest Int (B8).
// The public set observes the same behavior with other inputs in optional_op_output_in_one_up_to_int_max.
import Combine
import ProbeKit

func probe_Combine_Sequence_optional_op_output_in_one_up_to_int_max_other(_ r: Recorder) {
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
    let publisher: Optional<String>.Publisher = Optional<String>.Publisher("a").output(in: 2..<Int.max)
    r.record("stored", publisher.output)
    let log = Log()
    let subscriber = Sub<String>(log, initial: .unlimited)
    publisher.subscribe(subscriber)
    withExtendedLifetime(subscriber) {
        r.record("events", log.events)
    }
}
