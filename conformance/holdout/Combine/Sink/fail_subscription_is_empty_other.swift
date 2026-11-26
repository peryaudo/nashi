// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether the subscription Fail hands over has the identifier of Subscriptions.empty.
// The public set observes the same behavior with other inputs in fail_subscription_is_empty.
import Combine
import ProbeKit

func probe_Combine_Sink_fail_subscription_is_empty_other(_ r: Recorder) {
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
    enum Oops: Error, Equatable {
        case low
        case high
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
    let subscriber = Sub<String, Oops>(log, initial: nil)
    Fail<String, Oops>(error: .high).subscribe(subscriber)
    let identifier = subscriber.subscription?.combineIdentifier
    r.record("has subscription", identifier != nil)
    r.record("is empty", identifier == Subscriptions.empty.combineIdentifier)
}
