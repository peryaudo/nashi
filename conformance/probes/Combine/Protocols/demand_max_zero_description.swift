// SPDX-License-Identifier: Apache-2.0
// Bounds a recorded case (spec memo E9): max(_:) with the smallest count that is not negative.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_max_zero_description(_ r: Recorder) {
    let count: Int = 0
    let demand = Subscribers.Demand.max(count)
    r.record("max", demand.max)
    r.record("isUnlimited", demand == Subscribers.Demand.unlimited)
    r.record("description", demand.description)
}
