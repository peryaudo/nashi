// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether sends made before any request are delivered by the first request, and what a send after it delivers.
// The public set observes the same behavior with other inputs in object_publisher_later_request.
import Combine
import ProbeKit

func probe_Combine_Published_object_publisher_later_request_other(_ r: Recorder) {
    final class Log {
        var events: [String] = []
    }
    final class Sub<Input>: Subscriber {
        typealias Failure = Never
        let log: Log
        let initial: Subscribers.Demand?
        let each: Subscribers.Demand
        var subscription: (any Subscription)?
        var onValue: ((Input) -> Void)?
        init(_ log: Log, initial: Subscribers.Demand? = .unlimited, each: Subscribers.Demand = .none) {
            self.log = log
            self.initial = initial
            self.each = each
        }
        func receive(subscription: any Subscription) {
            log.events.append("subscription")
            self.subscription = subscription
            if let initial { subscription.request(initial) }
        }
        func receive(_ input: Input) -> Subscribers.Demand {
            log.events.append("value \(input)")
            onValue?(input)
            return each
        }
        func receive(completion: Subscribers.Completion<Never>) {
            log.events.append("finished")
        }
    }
    let log = Log()
    let publisher = ObservableObjectPublisher()
    let subscriber = Sub<Void>(log, initial: nil)
    publisher.subscribe(subscriber)
    for _ in 0..<3 { publisher.send() }
    log.events.append("request")
    subscriber.subscription?.request(.max(2))
    r.record("after request", log.events)
    publisher.send()
    r.record("after send", log.events)
}
