// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: what an unlimited subscriber receives from what Optional.Publisher.output(in:) returns for a receiver made from nil and a range from zero without an upper bound (B12).
import Combine
import ProbeKit

func probe_Combine_Sequence_optional_op_output_in_nil_from_zero_subscribed(_ r: Recorder) {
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
    let publisher: Optional<Int>.Publisher = Optional<Int>.Publisher(nil).output(in: 0...)
    r.record("stored", publisher.output)
    let log = Log()
    let subscriber = Sub<Int>(log, initial: .unlimited)
    publisher.subscribe(subscriber)
    withExtendedLifetime(subscriber) {
        r.record("events", log.events)
    }
}
