// SPDX-License-Identifier: Apache-2.0
// cancel() through the Subscription protocol reaches the conforming class.
import Combine
import ProbeKit

func probe_Combine_Protocols_subscription_existential_cancel(_ r: Recorder) {
    final class Link: Subscription {
        var calls: [String] = []
        func request(_ demand: Subscribers.Demand) {
            calls.append("request " + (demand.max.map { String($0) } ?? "unlimited"))
        }
        func cancel() { calls.append("cancel") }
    }
    let link = Link()
    let subscription: any Subscription = link
    subscription.request(.max(1))
    subscription.cancel()
    r.record("calls", link.calls)
}
