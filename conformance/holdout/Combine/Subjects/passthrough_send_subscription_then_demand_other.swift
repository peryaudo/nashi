// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: when a PassthroughSubject asks a subscription it was sent before any subscriber for values: when a subscriber attaches, or when it requests.
// The public set observes the same behavior with other inputs in passthrough_send_subscription_then_demand.
import Combine
import ProbeKit

func probe_Combine_Subjects_passthrough_send_subscription_then_demand_other(_ r: Recorder) {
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
    let log = Log()
    let subject = PassthroughSubject<String, Never>()
    let downstream = Log()
    subject.send(subscription: Sn(log, "upstream"))
    r.record("after send(subscription:)", log.events)
    let subscriber = Sub<String, Never>(downstream, initial: nil)
    subject.subscribe(subscriber)
    r.record("after a subscriber without demand", log.events)
    subscriber.subscription?.request(.max(3))
    r.record("after the first request", log.events)
    subscriber.subscription?.request(.max(1))
    r.record("after the second request", log.events)
    withExtendedLifetime(subject) {}
}
