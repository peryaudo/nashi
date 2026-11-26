// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether the subscription of Just has a text and a mirror of its own.
import Combine
import ProbeKit

func probe_Combine_Sink_just_subscription_is_describable(_ r: Recorder) {
    final class Log {
        var events: [String] = []
    }
    final class Sn: Subscription {
        let log: Log
        let name: String
        init(_ log: Log, _ name: String) {
            self.log = log
            self.name = name
        }
        func request(_ demand: Subscribers.Demand) {
            log.events.append("\(name) request \(demand.max.map { String($0) } ?? "unlimited")")
        }
        func cancel() {
            log.events.append("\(name) cancel")
        }
    }
    final class Sub<Input, Failure: Error>: Subscriber {
        let log: Log
        let initial: Subscribers.Demand?
        let cancelOnSubscription: Bool
        let cancelOnValue: Bool
        var subscription: (any Subscription)?
        init(_ log: Log, initial: Subscribers.Demand? = .unlimited, cancelOnSubscription: Bool = false, cancelOnValue: Bool = false) {
            self.log = log
            self.initial = initial
            self.cancelOnSubscription = cancelOnSubscription
            self.cancelOnValue = cancelOnValue
        }
        func receive(subscription: any Subscription) {
            log.events.append("subscription")
            self.subscription = subscription
            if cancelOnSubscription { subscription.cancel() }
            if let initial { subscription.request(initial) }
        }
        func receive(_ input: Input) -> Subscribers.Demand {
            log.events.append("value \(input)")
            if cancelOnValue { subscription?.cancel() }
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
    let subscriber = Sub<Int, Never>(log, initial: nil)
    Just<Int>(5).subscribe(subscriber)
    let subscription = subscriber.subscription
    r.record("has subscription", subscription != nil)
    r.record("CustomStringConvertible", subscription is any CustomStringConvertible)
    r.record("CustomReflectable", subscription is any CustomReflectable)
    r.record("CustomPlaygroundDisplayConvertible", subscription is any CustomPlaygroundDisplayConvertible)
}
