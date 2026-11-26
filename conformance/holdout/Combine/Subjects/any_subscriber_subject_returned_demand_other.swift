// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: the demand receive(_:) of an AnySubscriber made of a subject returns.
// The public set observes the same behavior with other inputs in any_subscriber_subject_returned_demand.
import Combine
import ProbeKit

func probe_Combine_Subjects_any_subscriber_subject_returned_demand_other(_ r: Recorder) {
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
    let log = Log()
    let subject = Custom<String, Never>(log)
    let erased = AnySubscriber<String, Never>(subject)
    erased.receive(subscription: Sn(log, "upstream"))
    let first = erased.receive("a")
    let second = erased.receive("b")
    r.record("demands", [first, second].map { $0.max.map { String($0) } ?? "unlimited" })
}
