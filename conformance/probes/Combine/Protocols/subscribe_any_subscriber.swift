// SPDX-License-Identifier: Apache-2.0
// A type-erased subscriber reaches receive(subscriber:) as an AnySubscriber.
import Combine
import ProbeKit

func probe_Combine_Protocols_subscribe_any_subscriber(_ r: Recorder) {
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
    let log = Log()
    let subscriber = Sub<Int, Never>(reply: .none)
    Spy<Int, Never>(log: log).subscribe(AnySubscriber(subscriber))
    r.record("types", log.types)
    r.record("calls", log.entries.count)
}
