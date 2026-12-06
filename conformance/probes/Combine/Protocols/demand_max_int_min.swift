// SPDX-License-Identifier: Apache-2.0
// Unspecified (spec memo N6): max(_:) with Int.min.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_max_int_min(_ r: Recorder) {
    let count: Int = Int.min
    let demand = Subscribers.Demand.max(count)
    r.record("max", demand.max)
    r.record("isUnlimited", demand == Subscribers.Demand.unlimited)
    r.record("description", demand.description)
}
