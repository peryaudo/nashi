// SPDX-License-Identifier: Apache-2.0
// A hand-written publisher drives a type-erased subscriber made of closures.
// The public set observes the same behavior with other inputs in any_closure_with_publisher.
import Combine
import ProbeKit

func probe_Combine_Protocols_any_closure_with_publisher_other(_ r: Recorder) {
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
    var events: [String] = []
    let subscriber = AnySubscriber<Int, Never>(receiveSubscription: { subscription in
        events.append("subscription")
        subscription.request(.max(2))
    }, receiveValue: { value in
        events.append("value \(value)")
        return value < 52 ? .max(1) : .none
    }, receiveCompletion: { _ in events.append("completion") })
    Counter<Never>(range: 50..<54, failure: nil).subscribe(subscriber)
    r.record("events", events)
}
