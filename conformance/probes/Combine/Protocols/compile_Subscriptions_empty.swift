// SPDX-License-Identifier: Apache-2.0
// Compile probe: the static property empty is a Subscription.
import Combine
import ProbeKit

func probe_Combine_Protocols_compile_Subscriptions_empty(_ r: Recorder) {
    let read: () -> any Subscription = { Subscriptions.empty }
    _ = read
    r.record("compiles", true)
}
