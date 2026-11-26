// SPDX-License-Identifier: Apache-2.0
// Each subscriber of one publisher gets its own subscription and elements.
import Combine
import ProbeKit

func probe_Combine_Protocols_flow_two_subscribers(_ r: Recorder) {
    final class Sub<Input, Failure: Error>: Subscriber {
        var events: [String] = []
        var subscriptions: [any Subscription] = []
        var reply: Subscribers.Demand
        var initial: Subscribers.Demand?
        var cancelAfter: Int?
        var received = 0
        init(reply: Subscribers.Demand, initial: Subscribers.Demand? = nil, cancelAfter: Int? = nil) {
            self.reply = reply
            self.initial = initial
            self.cancelAfter = cancelAfter
        }
        func receive(subscription: any Subscription) {
            events.append("subscription")
            subscriptions.append(subscription)
            if let initial { subscription.request(initial) }
        }
        func receive(_ input: Input) -> Subscribers.Demand {
            events.append("value \(input)")
            received += 1
            if received == cancelAfter { subscriptions.last?.cancel() }
            return reply
        }
        func receive(completion: Subscribers.Completion<Failure>) {
            switch completion {
            case .finished: events.append("finished")
            case .failure(let error): events.append("failure \(error)")
            }
        }
    }
    final class Inner<S: Subscriber>: Subscription where S.Input == Int {
        var downstream: S?
        var next: Int
        let end: Int
        let failure: S.Failure?
        var pending: Subscribers.Demand = .none
        var busy = false
        init(_ downstream: S, _ range: Range<Int>, _ failure: S.Failure?) {
            self.downstream = downstream
            self.next = range.lowerBound
            self.end = range.upperBound
            self.failure = failure
        }
        func request(_ demand: Subscribers.Demand) {
            pending += demand
            if busy { return }
            busy = true
            while let target = downstream, next < end, pending > 0 {
                pending -= 1
                let value = next
                next += 1
                pending += target.receive(value)
            }
            busy = false
            if next >= end, let target = downstream {
                downstream = nil
                if let failure {
                    target.receive(completion: .failure(failure))
                } else {
                    target.receive(completion: .finished)
                }
            }
        }
        func cancel() { downstream = nil }
    }
    struct Counter<Failure: Error>: Publisher {
        typealias Output = Int
        let range: Range<Int>
        let failure: Failure?
        func receive<S>(subscriber: S) where S: Subscriber, Failure == S.Failure, Int == S.Input {
            subscriber.receive(subscription: Inner(subscriber, range, failure))
        }
    }
    let subscriber = Sub<Int, Never>(reply: .none, initial: .max(1))
    let second = Sub<Int, Never>(reply: .none, initial: .max(3))
    let publisher = Counter<Never>(range: 0..<4, failure: nil)
    publisher.subscribe(subscriber)
    publisher.subscribe(second)
    r.record("secondEvents", second.events)
    r.record("sameSubscription", subscriber.subscriptions[0].combineIdentifier == second.subscriptions[0].combineIdentifier)
    r.record("events", subscriber.events)
}
