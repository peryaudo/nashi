// SPDX-License-Identifier: Apache-2.0
// send() exists for a Subject of Void whatever its failure type.
import Combine
import ProbeKit

func probe_Combine_Subjects_subject_send_void_failure_type(_ r: Recorder) {
    final class Log {
        var events: [String] = []
    }
    struct Failed: Error, Equatable {
        var code: Int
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
    let subject = Custom<Void, Failed>(log)
    subject.send()
    subject.send(completion: .failure(Failed(code: 7)))
    r.record("events", log.events)
}
