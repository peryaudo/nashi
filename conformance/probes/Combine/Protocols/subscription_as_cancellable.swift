// SPDX-License-Identifier: Apache-2.0
// A subscription is a Cancellable.
import Combine
import ProbeKit

func probe_Combine_Protocols_subscription_as_cancellable(_ r: Recorder) {
    final class Link: Subscription {
        var calls: [String] = []
        func request(_ demand: Subscribers.Demand) {
            calls.append("request " + (demand.max.map { String($0) } ?? "unlimited"))
        }
        func cancel() { calls.append("cancel") }
    }
    let link = Link()
    let subscription: any Subscription = link
    let cancellable: any Cancellable = subscription
    cancellable.cancel()
    cancellable.cancel()
    r.record("calls", link.calls)
}
