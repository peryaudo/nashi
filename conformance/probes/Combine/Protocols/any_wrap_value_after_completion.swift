// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether a type-erased subscriber still forwards after it forwarded a completion.
import Combine
import ProbeKit

func probe_Combine_Protocols_any_wrap_value_after_completion(_ r: Recorder) {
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
    let wrapped = Sub<Int, Never>(reply: .max(1))
    let erased = AnySubscriber(wrapped)
    erased.receive(completion: .finished)
    let demand = erased.receive(5)
    erased.receive(completion: .finished)
    r.record("events", wrapped.events)
    r.record("max", demand.max)
}
