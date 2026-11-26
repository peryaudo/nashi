// SPDX-License-Identifier: Apache-2.0
// Generic code that knows only Subject reaches send(_:) of a class that conforms to it.
// The public set observes the same behavior with other inputs in subject_custom_conformance.
import Combine
import ProbeKit

func probe_Combine_Subjects_subject_custom_conformance_other(_ r: Recorder) {
    final class Log {
        var events: [String] = []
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
    func feed<S: Subject>(_ subject: S, _ value: S.Output) {
        subject.send(value)
    }
    let log = Log()
    let subject = Custom<String, Never>(log)
    feed(subject, "a")
    feed(subject, "b")
    r.record("events", log.events)
}
