// SPDX-License-Identifier: Apache-2.0
// Generic code that knows only Subject reaches send(completion:) with .finished and with a failure.
import Combine
import ProbeKit

func probe_Combine_Subjects_subject_generic_send_completion(_ r: Recorder) {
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
    func end<S: Subject>(_ subject: S, _ completion: Subscribers.Completion<S.Failure>) {
        subject.send(completion: completion)
    }
    let log = Log()
    let subject = Custom<Int, Failed>(log)
    end(subject, .finished)
    end(subject, .failure(Failed(code: 7)))
    r.record("events", log.events)
}
