// SPDX-License-Identifier: Apache-2.0
// Subscribers of different types behind one type-erased type.
import Combine
import ProbeKit

func probe_Combine_Protocols_any_wrap_heterogeneous_array(_ r: Recorder) {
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
    final class Doubler: Subscriber {
        typealias Input = Int
        typealias Failure = Never
        var seen: [Int] = []
        func receive(subscription: any Subscription) {}
        func receive(_ input: Int) -> Subscribers.Demand {
            seen.append(input * 2)
            return .max(1)
        }
        func receive(completion: Subscribers.Completion<Never>) {}
    }
    let plain = Sub<Int, Never>(reply: .none)
    let doubler = Doubler()
    let all: [AnySubscriber<Int, Never>] = [AnySubscriber(plain), AnySubscriber(doubler)]
    let demands = all.map { $0.receive(21).max }
    r.record("plainEvents", plain.events)
    r.record("doubled", doubler.seen)
    r.record("demands", demands)
}
