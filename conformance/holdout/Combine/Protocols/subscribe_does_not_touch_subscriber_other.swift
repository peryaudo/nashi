// SPDX-License-Identifier: Apache-2.0
// Whether subscribe(_:) itself calls the subscriber when the publisher does not.
// The public set observes the same behavior with other inputs in subscribe_does_not_touch_subscriber.
import Combine
import ProbeKit

func probe_Combine_Protocols_subscribe_does_not_touch_subscriber_other(_ r: Recorder) {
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
    final class Log {
        var entries: [String] = []
        var identifiers: [CombineIdentifier] = []
        var types: [String] = []
    }
    struct Spy<Output, Failure: Error>: Publisher {
        let log: Log
        func receive<S>(subscriber: S) where S: Subscriber, Failure == S.Failure, Output == S.Input {
            log.entries.append("receive(subscriber:)")
            log.identifiers.append(subscriber.combineIdentifier)
            log.types.append(String(describing: S.self))
        }
    }
    let subscriber = Sub<[Int], Failed>(reply: .max(4), initial: .max(1))
    let publisher = Spy<[Int], Failed>(log: Log())
    publisher.subscribe(subscriber)
    publisher.subscribe(subscriber)
    r.record("events", subscriber.events)
    r.record("subscriptions", subscriber.subscriptions.count)
}
