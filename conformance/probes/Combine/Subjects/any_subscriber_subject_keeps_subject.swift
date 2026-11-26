// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether an AnySubscriber made of a subject keeps the subject alive, also after a completion.
import Combine
import ProbeKit

func probe_Combine_Subjects_any_subscriber_subject_keeps_subject(_ r: Recorder) {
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
    let log = Log()
    var subject: Custom<Int, Never>? = Custom<Int, Never>(log)
    weak var weakSubject: Custom<Int, Never>?
    weakSubject = subject
    let erased = AnySubscriber<Int, Never>(subject!)
    subject = nil
    r.record("subject alive", weakSubject != nil)
    erased.receive(completion: .finished)
    r.record("subject alive after finished", weakSubject != nil)
    withExtendedLifetime(erased) {}
}
