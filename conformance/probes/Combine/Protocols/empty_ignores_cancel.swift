// SPDX-License-Identifier: Apache-2.0
// The empty subscription can be cancelled and requested from in any order.
import Combine
import ProbeKit

func probe_Combine_Protocols_empty_ignores_cancel(_ r: Recorder) {
    let subscription = Subscriptions.empty
    subscription.cancel()
    subscription.cancel()
    subscription.request(.max(1))
    subscription.cancel()
    r.record("stillUsable", true)
    r.record("identifierStable", subscription.combineIdentifier == subscription.combineIdentifier)
}
