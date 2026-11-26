// SPDX-License-Identifier: Apache-2.0
// A copy of a type-erased subscriber reaches the same wrapped subscriber.
import Combine
import ProbeKit

func probe_Combine_Protocols_any_wrap_copy_shares_subscriber(_ r: Recorder) {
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
    let wrapped = Sub<Int, Never>(reply: .none)
    let erased = AnySubscriber(wrapped)
    let copy = erased
    _ = erased.receive(1)
    _ = copy.receive(2)
    r.record("events", wrapped.events)
    r.record("sameIdentifier", erased.combineIdentifier == copy.combineIdentifier)
}
