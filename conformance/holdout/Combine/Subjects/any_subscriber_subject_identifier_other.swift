// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether two AnySubscribers made of one subject share an identifier, and whether it is the one of the subject object.
// The public set observes the same behavior with other inputs in any_subscriber_subject_identifier.
import Combine
import ProbeKit

func probe_Combine_Subjects_any_subscriber_subject_identifier_other(_ r: Recorder) {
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
    let subject = Custom<String, Never>(log)
    let erased = AnySubscriber<String, Never>(subject)
    let second = AnySubscriber<String, Never>(subject)
    r.record("two erasures share an identifier", erased.combineIdentifier == second.combineIdentifier)
    r.record("identifier of the subject object", erased.combineIdentifier == CombineIdentifier(subject))
    let other = AnySubscriber<String, Never>(Custom<String, Never>(log))
    r.record("differs for another subject", erased.combineIdentifier != other.combineIdentifier)
}
