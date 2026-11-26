// SPDX-License-Identifier: Apache-2.0
// Whether a type-erased subscriber has the identifier of the subscriber it wraps.
// The public set observes the same behavior with other inputs in any_wrap_identifier.
import Combine
import ProbeKit

func probe_Combine_Protocols_any_wrap_identifier_other(_ r: Recorder) {
    final class Sub<Input, Failure: Error>: Subscriber {
        var events: [String] = []
        var subscriptions: [any Subscription] = []
        var reply: Subscribers.Demand
        var initial: Subscribers.Demand?
        var cancelAfter: Int?
        var received = 0
        init(reply: Subscribers.Demand, initial: Subscribers.Demand? = nil, cancelAfter: Int? = nil) {
            self.reply = reply
            self.initial = initial
            self.cancelAfter = cancelAfter
        }
        func receive(subscription: any Subscription) {
            events.append("subscription")
            subscriptions.append(subscription)
            if let initial { subscription.request(initial) }
        }
        func receive(_ input: Input) -> Subscribers.Demand {
            events.append("value \(input)")
            received += 1
            if received == cancelAfter { subscriptions.last?.cancel() }
            return reply
        }
        func receive(completion: Subscribers.Completion<Failure>) {
            switch completion {
            case .finished: events.append("finished")
            case .failure(let error): events.append("failure \(error)")
            }
        }
    }
    struct Failed: Error, Hashable, Codable {
        var code: Int
    }
    let wrapped = Sub<String, Failed>(reply: .unlimited)
    let erased = AnySubscriber(wrapped)
    r.record("equalsWrapped", erased.combineIdentifier == wrapped.combineIdentifier)
    r.record("stable", erased.combineIdentifier == erased.combineIdentifier)
}
