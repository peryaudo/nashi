// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: what a nonzero request on the subscription of Just does from inside receive(_:) while the value is delivered.
// The public set observes the same behavior with other inputs in just_request_in_value.
// It takes the place of just_request_none_after_finish_other, deleted in cycle 43 because it ended the oracle host's process: request(.none) on the subscription of Just<Int>(-9) whose subscriber had requested .max(1) and logged the value and .finished; the public goldens just_request_after_finish and just_delivers_value_and_finishes bound that case.
import Combine
import ProbeKit

func probe_Combine_Sink_just_request_in_value_other(_ r: Recorder) {
    final class Log {
        var events: [String] = []
    }
    final class Sub<Input, Failure: Error>: Subscriber {
        let log: Log
        let initial: Subscribers.Demand?
        let cancelThenRequestNoneOnSubscription: Bool
        let requestOnValue: Subscribers.Demand?
        var subscription: (any Subscription)?
        init(_ log: Log, initial: Subscribers.Demand?, cancelThenRequestNoneOnSubscription: Bool = false, requestOnValue: Subscribers.Demand? = nil) {
            self.log = log
            self.initial = initial
            self.cancelThenRequestNoneOnSubscription = cancelThenRequestNoneOnSubscription
            self.requestOnValue = requestOnValue
        }
        func receive(subscription: any Subscription) {
            log.events.append("subscription")
            self.subscription = subscription
            if cancelThenRequestNoneOnSubscription {
                subscription.cancel()
                subscription.request(.none)
            }
            if let initial { subscription.request(initial) }
        }
        func receive(_ input: Input) -> Subscribers.Demand {
            log.events.append("value \(input)")
            if let requestOnValue {
                subscription?.request(requestOnValue)
                log.events.append("after")
            }
            return .none
        }
        func receive(completion: Subscribers.Completion<Failure>) {
            switch completion {
            case .finished: log.events.append("finished")
            case .failure(let error): log.events.append("failure \(error)")
            }
        }
    }
    let log = Log()
    let subscriber = Sub<Int, Never>(log, initial: .unlimited, requestOnValue: .max(3))
    Just<Int>(-9).subscribe(subscriber)
    r.record("events", log.events)
}
