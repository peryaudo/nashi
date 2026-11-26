// SPDX-License-Identifier: Apache-2.0
// Fail attached to a PassthroughSubject fails the subject's subscriber.
import Combine
import ProbeKit

func probe_Combine_Subjects_subscribe_subject_fail_to_passthrough(_ r: Recorder) {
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
    let subject = PassthroughSubject<Int, Failed>()
    let subscriber = Sub<Int, Failed>(log)
    subject.subscribe(subscriber)
    let cancellable = Fail<Int, Failed>(error: Failed(code: 7)).subscribe(subject)
    r.record("events", log.events)
    withExtendedLifetime(cancellable) {}
}
