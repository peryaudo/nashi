// SPDX-License-Identifier: Apache-2.0
// A subscriber stores the subscription it receives and uses it later.
// The public set observes the same behavior with other inputs in subscription_handed_to_subscriber.
import Combine
import ProbeKit

func probe_Combine_Protocols_subscription_handed_to_subscriber_other(_ r: Recorder) {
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
    final class Link: Subscription {
        var calls: [String] = []
        func request(_ demand: Subscribers.Demand) {
            calls.append("request " + (demand.max.map { String($0) } ?? "unlimited"))
        }
        func cancel() { calls.append("cancel") }
    }
    let link = Link()
    let subscriber = Sub<String, Never>(reply: .none, initial: .unlimited)
    subscriber.receive(subscription: link)
    subscriber.subscriptions.first?.request(.max(40))
    subscriber.subscriptions.first?.request(.none)
    r.record("calls", link.calls)
    r.record("sameIdentifier", subscriber.subscriptions.first?.combineIdentifier == link.combineIdentifier)
}
