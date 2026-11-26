// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether the attachment keeps the subject alive, and whether cancel() lets go of it.
import Combine
import ProbeKit

func probe_Combine_Subjects_subscribe_subject_keeps_subject(_ r: Recorder) {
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
    var subject: Custom<Int, Never>? = Custom<Int, Never>(log)
    weak var weakSubject: Custom<Int, Never>?
    weakSubject = subject
    let cancellable = manual.subscribe(subject!)
    subject = nil
    r.record("subject alive while attached", weakSubject != nil)
    cancellable.cancel()
    r.record("subject alive after cancel", weakSubject != nil)
    withExtendedLifetime(manual) {}
}
