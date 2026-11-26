// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: an in-place sum with an integer beyond Int.max.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_plus_assign_int_overflow(_ r: Recorder) {
    var value: Subscribers.Demand = .max(Int.max)
    let rhs: Int = 2
    value += rhs
    r.record("max", value.max)
    r.record("isUnlimited", value == Subscribers.Demand.unlimited)
}
