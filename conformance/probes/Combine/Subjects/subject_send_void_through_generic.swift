// SPDX-License-Identifier: Apache-2.0
// send() reached from generic code calls send(_:) once per call.
import Combine
import ProbeKit

func probe_Combine_Subjects_subject_send_void_through_generic(_ r: Recorder) {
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
    func signal<S: Subject>(_ subject: S, times: Int) where S.Output == Void {
        for _ in 0..<times { subject.send() }
    }
    let log = Log()
    let subject = Custom<Void, Never>(log)
    signal(subject, times: 2)
    r.record("events", log.events)
}
