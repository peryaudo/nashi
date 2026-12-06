// SPDX-License-Identifier: Apache-2.0
// Unspecified (spec memo N6): max(_:) with a negative count.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_max_negative_one(_ r: Recorder) {
    let count: Int = -1
    let demand = Subscribers.Demand.max(count)
    r.record("max", demand.max)
    r.record("isUnlimited", demand == Subscribers.Demand.unlimited)
    r.record("description", demand.description)
}
