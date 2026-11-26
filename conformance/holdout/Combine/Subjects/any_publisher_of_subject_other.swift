// SPDX-License-Identifier: Apache-2.0
// What is sent to a subject reaches the subscriber of the AnyPublisher that wraps it.
// The public set observes the same behavior with other inputs in any_publisher_of_subject.
import Combine
import ProbeKit

func probe_Combine_Subjects_any_publisher_of_subject_other(_ r: Recorder) {
    final class Log {
        var events: [String] = []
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
    let erased = AnyPublisher<String, Never>(subject)
    erased.subscribe(Sub<String, Never>(log))
    subject.send("a")
    subject.send("b")
    subject.send(completion: .finished)
    r.record("events", log.events)
}
