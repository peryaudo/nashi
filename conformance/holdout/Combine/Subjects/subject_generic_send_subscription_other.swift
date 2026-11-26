// SPDX-License-Identifier: Apache-2.0
// Generic code that knows only Subject hands send(subscription:) the very subscription it was given.
// The public set observes the same behavior with other inputs in subject_generic_send_subscription.
import Combine
import ProbeKit

func probe_Combine_Subjects_subject_generic_send_subscription_other(_ r: Recorder) {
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
    func attach<S: Subject>(_ subject: S, _ subscription: any Subscription) {
        subject.send(subscription: subscription)
    }
    let log = Log()
    let subject = Custom<String, Never>(log)
    let subscription = Sn(log, "source")
    attach(subject, subscription)
    r.record("events", log.events)
    r.record("same subscription", subject.subscription.map { $0.combineIdentifier == subscription.combineIdentifier } ?? false)
}
