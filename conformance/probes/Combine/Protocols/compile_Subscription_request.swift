// SPDX-License-Identifier: Apache-2.0
// Compile probe: request(_:) takes a demand.
import Combine
import ProbeKit

func probe_Combine_Protocols_compile_Subscription_request(_ r: Recorder) {
    func call(_ subscription: any Subscription, _ demand: Subscribers.Demand) {
        let result: Void = subscription.request(demand)
        _ = result
    }
    r.record("compiles", true)
}
