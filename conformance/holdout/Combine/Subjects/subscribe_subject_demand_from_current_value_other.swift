// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: when a CurrentValueSubject attached to a publisher requests values from it: at once, when a subscriber attaches, or when the subscriber requests.
// The public set observes the same behavior with other inputs in subscribe_subject_demand_from_current_value.
import Combine
import ProbeKit

func probe_Combine_Subjects_subscribe_subject_demand_from_current_value_other(_ r: Recorder) {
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
    final class Sub<Input, Failure: Error>: Subscriber {
        let log: Log
        let initial: Subscribers.Demand?
        let each: Subscribers.Demand
        var subscription: (any Subscription)?
        var onSubscription: ((any Subscription) -> Void)?
        var onValue: ((Input) -> Void)?
        init(_ log: Log, initial: Subscribers.Demand? = .unlimited, each: Subscribers.Demand = .none) {
            self.log = log
            self.initial = initial
            self.each = each
        }
        func receive(subscription: any Subscription) {
            log.events.append("subscription")
            self.subscription = subscription
            onSubscription?(subscription)
            if let initial { subscription.request(initial) }
        }
        func receive(_ input: Input) -> Subscribers.Demand {
            log.events.append("value \(input)")
            onValue?(input)
            return each
        }
        func receive(completion: Subscribers.Completion<Failure>) {
            switch completion {
            case .finished: log.events.append("finished")
            case .failure(let error): log.events.append("failure \(error)")
            }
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
    let log = Log()
    let manual = Manual<String, Never>()
    let subject = CurrentValueSubject<String, Never>("z")
    let cancellable = manual.subscribe(subject)
    guard let upstream = manual.subscribers.first else {
        r.record("publisher received a subscriber", false)
        return
    }
    let requests = Log()
    upstream.receive(subscription: Sn(requests, "upstream"))
    r.record("without a subscriber", requests.events)
    let subscriber = Sub<String, Never>(log, initial: nil)
    subject.subscribe(subscriber)
    r.record("subscriber without demand", requests.events)
    subscriber.subscription?.request(.max(3))
    r.record("after a request", requests.events)
    subscriber.subscription?.request(.max(1))
    r.record("after a second request", requests.events)
    withExtendedLifetime(cancellable) {}
}
