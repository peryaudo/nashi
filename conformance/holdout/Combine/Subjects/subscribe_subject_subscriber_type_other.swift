// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: what subscribe(_:) with a subject hands the publisher: how many subscribers, whether an AnySubscriber, whether an object.
// The public set observes the same behavior with other inputs in subscribe_subject_subscriber_type.
import Combine
import ProbeKit

func probe_Combine_Subjects_subscribe_subject_subscriber_type_other(_ r: Recorder) {
    final class Log {
        var events: [String] = []
    }
    final class Manual<Output, Failure: Error>: Publisher {
        var subscribers: [AnySubscriber<Output, Failure>] = []
        var seen: [Any] = []
        func receive<S: Subscriber>(subscriber: S) where S.Input == Output, S.Failure == Failure {
            seen.append(subscriber)
            subscribers.append(AnySubscriber(subscriber))
        }
    }
    final class Custom<Output, Failure: Error>: Subject {
        let log: Log
        let demand: Subscribers.Demand?
        var subscription: (any Subscription)?
        init(_ log: Log, demand: Subscribers.Demand? = nil) {
            self.log = log
            self.demand = demand
        }
        func send(_ value: Output) {
            log.events.append("send \(value)")
        }
        func send(completion: Subscribers.Completion<Failure>) {
            switch completion {
            case .finished: log.events.append("send finished")
            case .failure(let error): log.events.append("send failure \(error)")
            }
        }
        func send(subscription: any Subscription) {
            log.events.append("send subscription")
            self.subscription = subscription
            if let demand { subscription.request(demand) }
        }
        func receive<S: Subscriber>(subscriber: S) where S.Input == Output, S.Failure == Failure {
            log.events.append("receive subscriber")
        }
    }
    let log = Log()
    let manual = Manual<String, Never>()
    let subject = Custom<String, Never>(log)
    let cancellable = manual.subscribe(subject)
    r.record("subscribers received", manual.seen.count)
    r.record("is an AnySubscriber", manual.seen.first.map { $0 is AnySubscriber<String, Never> } ?? false)
    r.record("is a class instance", manual.seen.first.map { type(of: $0) is AnyClass } ?? false)
    r.record("subject was sent", log.events)
    withExtendedLifetime(cancellable) {}
}
