// SPDX-License-Identifier: Apache-2.0
// A type-erased subscriber hands the subscription to the subscriber it wraps.
// The public set observes the same behavior with other inputs in any_wrap_forwards_subscription.
import Combine
import ProbeKit

func probe_Combine_Protocols_any_wrap_forwards_subscription_other(_ r: Recorder) {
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
    let wrapped = Sub<String, Never>(reply: .none, initial: .max(6))
    let erased = AnySubscriber(wrapped)
    erased.receive(subscription: link)
    r.record("events", wrapped.events)
    r.record("sameSubscription", wrapped.subscriptions.map { $0.combineIdentifier == link.combineIdentifier })
    r.record("subscriptionCalls", link.calls)
}
