// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: what a type-erased subscriber does with a second subscription.
import Combine
import ProbeKit

func probe_Combine_Protocols_any_wrap_second_subscription(_ r: Recorder) {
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
    let first = Link()
    let second = Link()
    let wrapped = Sub<Int, Never>(reply: .none)
    let erased = AnySubscriber(wrapped)
    erased.receive(subscription: first)
    erased.receive(subscription: second)
    r.record("events", wrapped.events)
    r.record("firstCalls", first.calls)
    r.record("secondCalls", second.calls)
}
