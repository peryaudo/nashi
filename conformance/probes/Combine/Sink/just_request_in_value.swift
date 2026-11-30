// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: what a nonzero request on the subscription of Just does from inside receive(_:) while the value is delivered.
import Combine
import ProbeKit

func probe_Combine_Sink_just_request_in_value(_ r: Recorder) {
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
    let subscriber = Sub<Int, Never>(log, initial: .max(1), requestOnValue: .max(1))
    Just<Int>(5).subscribe(subscriber)
    r.record("events", log.events)
}
