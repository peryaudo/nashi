// SPDX-License-Identifier: Apache-2.0
// request(_:) through the Subscription protocol reaches the conforming class.
// The public set observes the same behavior with other inputs in subscription_existential_request.
import Combine
import ProbeKit

func probe_Combine_Protocols_subscription_existential_request_other(_ r: Recorder) {
    final class Link: Subscription {
        var calls: [String] = []
        func request(_ demand: Subscribers.Demand) {
            calls.append("request " + (demand.max.map { String($0) } ?? "unlimited"))
        }
        func cancel() { calls.append("cancel") }
    }
    let link = Link()
    let subscriptions: [any Subscription] = [link, link]
    for (index, subscription) in subscriptions.enumerated() {
        subscription.request(.max(10 + index))
    }
    r.record("calls", link.calls)
}
