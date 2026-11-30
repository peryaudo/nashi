// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: what request(.none) on the subscription of Just does after the value and the end were delivered.
// The public set observes the same behavior with other inputs in just_request_none_after_finish.
import Combine
import ProbeKit

func probe_Combine_Sink_just_request_none_after_finish_other(_ r: Recorder) {
    final class Log {
        var events: [String] = []
    }
    final class Sub<Input, Failure: Error>: Subscriber {
        let log: Log
        let initial: Subscribers.Demand?
        let cancelThenRequestNoneOnSubscription: Bool
        let requestNoneOnValue: Bool
        var subscription: (any Subscription)?
        init(_ log: Log, initial: Subscribers.Demand?, cancelThenRequestNoneOnSubscription: Bool = false, requestNoneOnValue: Bool = false) {
            self.log = log
            self.initial = initial
            self.cancelThenRequestNoneOnSubscription = cancelThenRequestNoneOnSubscription
            self.requestNoneOnValue = requestNoneOnValue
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
            if requestNoneOnValue {
                subscription?.request(.none)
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
    let subscriber = Sub<Int, Never>(log, initial: .max(1))
    Just<Int>(-9).subscribe(subscriber)
    subscriber.subscription?.request(.none)
    log.events.append("after")
    r.record("events", log.events)
}
