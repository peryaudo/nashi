// SPDX-License-Identifier: Apache-2.0
// A publisher that hands out the empty subscription leaves its subscriber waiting.
// The public set observes the same behavior with other inputs in empty_from_publisher.
import Combine
import ProbeKit

func probe_Combine_Protocols_empty_from_publisher_other(_ r: Recorder) {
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
    struct Silent: Publisher {
        typealias Output = String
        typealias Failure = Never
        func receive<S>(subscriber: S) where S: Subscriber, Never == S.Failure, String == S.Input {
            subscriber.receive(subscription: Subscriptions.empty)
        }
    }
    let subscriber = Sub<String, Never>(reply: .none, initial: .unlimited)
    let publisher = Silent()
    publisher.subscribe(subscriber)
    publisher.subscribe(AnySubscriber(subscriber))
    r.record("events", subscriber.events)
}
