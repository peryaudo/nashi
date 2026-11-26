// SPDX-License-Identifier: Apache-2.0
// What a type-erased subscriber made of closures does with later subscriptions.
// The public set observes the same behavior with other inputs in any_closure_second_subscription.
import Combine
import ProbeKit

func probe_Combine_Protocols_any_closure_third_subscription(_ r: Recorder) {
    final class Link: Subscription {
        var calls: [String] = []
        func request(_ demand: Subscribers.Demand) {
            calls.append("request " + (demand.max.map { String($0) } ?? "unlimited"))
        }
        func cancel() { calls.append("cancel") }
    }
    let links = [Link(), Link(), Link()]
    var received = 0
    let subscriber = AnySubscriber<String, Never>(receiveSubscription: { _ in received += 1 })
    for link in links { subscriber.receive(subscription: link) }
    r.record("received", received)
    r.record("firstCalls", links[0].calls)
    r.record("secondCalls", links[1].calls + links[2].calls)
}
