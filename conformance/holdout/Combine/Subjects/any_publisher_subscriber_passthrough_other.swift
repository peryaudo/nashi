// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether the wrapped publisher is handed the very subscriber that was attached to the AnyPublisher.
// The public set observes the same behavior with other inputs in any_publisher_subscriber_passthrough.
import Combine
import ProbeKit

func probe_Combine_Subjects_any_publisher_subscriber_passthrough_other(_ r: Recorder) {
    final class Log {
        var events: [String] = []
    }
    final class Sub<Input, Failure: Error>: Subscriber {
        let log: Log
        let initial: Subscribers.Demand?
        let each: Subscribers.Demand
        var subscription: (any Subscription)?
        var onSubscription: ((any Subscription) -> Void)?
        var onValue: ((Input) -> Void)?
        init(_ log: Log, initial: Subscribers.Demand? = .unlimited, each: Subscribers.Demand = .none) {
            self.log = log
            self.initial = initial
            self.each = each
        }
        func receive(subscription: any Subscription) {
            log.events.append("subscription")
            self.subscription = subscription
            onSubscription?(subscription)
            if let initial { subscription.request(initial) }
        }
        func receive(_ input: Input) -> Subscribers.Demand {
            log.events.append("value \(input)")
            onValue?(input)
            return each
        }
        func receive(completion: Subscribers.Completion<Failure>) {
            switch completion {
            case .finished: log.events.append("finished")
            case .failure(let error): log.events.append("failure \(error)")
            }
        }
    }
    final class Manual<Output, Failure: Error>: Publisher {
        var subscribers: [AnySubscriber<Output, Failure>] = []
        var seen: [Any] = []
        func receive<S: Subscriber>(subscriber: S) where S.Input == Output, S.Failure == Failure {
            seen.append(subscriber)
            subscribers.append(AnySubscriber(subscriber))
        }
    }
    let log = Log()
    let manual = Manual<String, Never>()
    let erased = AnyPublisher<String, Never>(manual)
    let subscriber = Sub<String, Never>(log)
    erased.subscribe(subscriber)
    r.record("subscribers received", manual.seen.count)
    r.record("has the subscriber's type", manual.seen.first.map { $0 is Sub<String, Never> } ?? false)
    r.record("is the same object", manual.seen.first.map { ($0 as? Sub<String, Never>) === subscriber } ?? false)
}
