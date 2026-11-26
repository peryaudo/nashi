// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether a failure sent to a PassthroughSubject after .finished reaches the subscriber.
// The public set observes the same behavior with other inputs in passthrough_completion_twice.
import Combine
import ProbeKit

func probe_Combine_Subjects_passthrough_completion_twice_other(_ r: Recorder) {
    final class Log {
        var events: [String] = []
    }
    struct Failed: Error, Equatable {
        var code: Int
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
    let subject = PassthroughSubject<String, Failed>()
    let subscriber = Sub<String, Failed>(log)
    subject.subscribe(subscriber)
    subject.send(completion: .finished)
    subject.send(completion: .failure(Failed(code: 9)))
    r.record("events", log.events)
}
