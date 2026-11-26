// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether the identifier Combine gives a class instance is the one made from that object.
import Combine
import ProbeKit

func probe_Combine_Protocols_class_identifier_is_object_identifier(_ r: Recorder) {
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
    let subscriber = Sub<Int, Never>(reply: .none)
    r.record("equal", subscriber.combineIdentifier == CombineIdentifier(subscriber))
    r.record("sameText", subscriber.combineIdentifier.description == CombineIdentifier(subscriber).description)
}
