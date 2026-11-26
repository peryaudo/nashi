// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: what a type-erased subscriber made of closures does with a second subscription.
import Combine
import ProbeKit

func probe_Combine_Protocols_any_closure_second_subscription(_ r: Recorder) {
    final class Link: Subscription {
        var calls: [String] = []
        func request(_ demand: Subscribers.Demand) {
            calls.append("request " + (demand.max.map { String($0) } ?? "unlimited"))
        }
        func cancel() { calls.append("cancel") }
    }
    let first = Link()
    let second = Link()
    var received = 0
    let subscriber = AnySubscriber<Int, Never>(receiveSubscription: { _ in received += 1 })
    subscriber.receive(subscription: first)
    subscriber.receive(subscription: second)
    r.record("received", received)
    r.record("firstCalls", first.calls)
    r.record("secondCalls", second.calls)
}
