// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether the subject receives the publisher's own subscription, so that its request reaches the publisher unchanged.
// The public set observes the same behavior with other inputs in subscribe_subject_passes_subscription.
import Combine
import ProbeKit

func probe_Combine_Subjects_subscribe_subject_passes_subscription_other(_ r: Recorder) {
    final class Log {
        var events: [String] = []
    }
    final class Sn: Subscription {
        let log: Log
        let name: String
        init(_ log: Log, _ name: String) {
            self.log = log
            self.name = name
        }
        func request(_ demand: Subscribers.Demand) {
            log.events.append("\(name) request \(demand.max.map { String($0) } ?? "unlimited")")
        }
        func cancel() {
            log.events.append("\(name) cancel")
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
    let subject = Custom<String, Never>(log, demand: .max(3))
    let cancellable = manual.subscribe(subject)
    guard let upstream = manual.subscribers.first else {
        r.record("publisher received a subscriber", false)
        return
    }
    let subscription = Sn(log, "upstream")
    upstream.receive(subscription: subscription)
    r.record("events", log.events)
    r.record("same subscription", subject.subscription.map { $0.combineIdentifier == subscription.combineIdentifier } ?? false)
    withExtendedLifetime(cancellable) {}
}
