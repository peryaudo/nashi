// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether max(Int.max) is finite or the unlimited demand.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_max_int_max(_ r: Recorder) {
    let demand = Subscribers.Demand.max(Int.max)
    r.record("max", demand.max)
    r.record("equalsUnlimited", demand == Subscribers.Demand.unlimited)
}
