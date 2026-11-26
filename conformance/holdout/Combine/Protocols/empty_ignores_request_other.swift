// SPDX-License-Identifier: Apache-2.0
// The empty subscription delivers nothing whatever is requested.
// The public set observes the same behavior with other inputs in empty_ignores_request.
import Combine
import ProbeKit

func probe_Combine_Protocols_empty_ignores_request_other(_ r: Recorder) {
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
    let subscriber = Sub<String, Never>(reply: .unlimited, initial: .unlimited)
    subscriber.receive(subscription: Subscriptions.empty)
    for count in [0, 1, 50] { subscriber.subscriptions.first?.request(.max(count)) }
    r.record("events", subscriber.events)
}
