// SPDX-License-Identifier: Apache-2.0
// receive() on a structure that subscribes to Void.
import Combine
import ProbeKit

func probe_Combine_Protocols_receive_void_struct_subscriber(_ r: Recorder) {
    final class Counter {
        var count = 0
    }
    struct Tick: Subscriber {
        typealias Input = Void
        typealias Failure = Never
        let counter: Counter
        let combineIdentifier = CombineIdentifier()
        func receive(subscription: any Subscription) {}
        func receive(_ input: Void) -> Subscribers.Demand {
            counter.count += 1
            return .max(counter.count)
        }
        func receive(completion: Subscribers.Completion<Never>) {}
    }
    let counter = Counter()
    let tick = Tick(counter: counter)
    let first = tick.receive()
    let second = tick.receive()
    r.record("count", counter.count)
    r.record("firstMax", first.max)
    r.record("secondMax", second.max)
}
