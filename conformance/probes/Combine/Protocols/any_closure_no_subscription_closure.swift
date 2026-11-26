// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether a type-erased subscriber without a subscription closure requests from or cancels the subscription.
import Combine
import ProbeKit

func probe_Combine_Protocols_any_closure_no_subscription_closure(_ r: Recorder) {
    final class Link: Subscription {
        var calls: [String] = []
        func request(_ demand: Subscribers.Demand) {
            calls.append("request " + (demand.max.map { String($0) } ?? "unlimited"))
        }
        func cancel() { calls.append("cancel") }
    }
    let link = Link()
    let subscriber = AnySubscriber<Int, Never>()
    subscriber.receive(subscription: link)
    r.record("subscriptionCalls", link.calls)
}
