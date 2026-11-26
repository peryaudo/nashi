// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether a value the publisher delivers before any subscription reaches the subject.
import Combine
import ProbeKit

func probe_Combine_Subjects_subscribe_subject_value_before_subscription(_ r: Recorder) {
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
    let manual = Manual<Int, Never>()
    let subject = Custom<Int, Never>(log)
    let cancellable = manual.subscribe(subject)
    guard let upstream = manual.subscribers.first else {
        r.record("publisher received a subscriber", false)
        return
    }
    _ = upstream.receive(1)
    r.record("events", log.events)
    withExtendedLifetime(cancellable) {}
}
