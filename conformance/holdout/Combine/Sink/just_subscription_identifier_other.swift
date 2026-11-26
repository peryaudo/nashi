// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether each subscriber of Just gets a subscription of its own, different from Subscriptions.empty.
// The public set observes the same behavior with other inputs in just_subscription_identifier.
import Combine
import ProbeKit

func probe_Combine_Sink_just_subscription_identifier_other(_ r: Recorder) {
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
    let just = Just<String>("hello")
    let first = Sub<String, Never>(log, initial: nil)
    let second = Sub<String, Never>(log, initial: nil)
    just.subscribe(first)
    just.subscribe(second)
    let one = first.subscription?.combineIdentifier
    let two = second.subscription?.combineIdentifier
    r.record("both set", one != nil && two != nil)
    r.record("distinct", one != two)
    r.record("first is empty", one == Subscriptions.empty.combineIdentifier)
}
