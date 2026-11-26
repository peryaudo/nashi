// SPDX-License-Identifier: Apache-2.0
// A PassthroughSubject still delivers what it is sent after the attachment to a publisher was cancelled.
import Combine
import ProbeKit

func probe_Combine_Subjects_subscribe_subject_cancel_leaves_subject_usable(_ r: Recorder) {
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
    let manual = Manual<Int, Never>()
    let subject = PassthroughSubject<Int, Never>()
    let subscriber = Sub<Int, Never>(log)
    subject.subscribe(subscriber)
    let cancellable = manual.subscribe(subject)
    guard let upstream = manual.subscribers.first else {
        r.record("publisher received a subscriber", false)
        return
    }
    let requests = Log()
    upstream.receive(subscription: Sn(requests, "upstream"))
    _ = upstream.receive(1)
    cancellable.cancel()
    _ = upstream.receive(2)
    subject.send(3)
    r.record("events", log.events)
}
