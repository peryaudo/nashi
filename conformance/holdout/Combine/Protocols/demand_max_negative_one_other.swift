// SPDX-License-Identifier: Apache-2.0
// max(_:) with a negative count.
// The public set observes the same behavior with other inputs in demand_max_negative_one.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_max_negative_one_other(_ r: Recorder) {
    let count: Int = -7
    let demand = Subscribers.Demand.max(count)
    r.record("max", demand.max)
    r.record("isUnlimited", demand == Subscribers.Demand.unlimited)
    r.record("description", demand.description)
}
