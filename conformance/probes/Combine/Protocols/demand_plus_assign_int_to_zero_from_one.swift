// SPDX-License-Identifier: Apache-2.0
// Bounds a recorded case (spec memo E11): adding in place a negative integer that leaves exactly zero.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_plus_assign_int_to_zero_from_one(_ r: Recorder) {
    var value: Subscribers.Demand = .max(1)
    let rhs: Int = -1
    value += rhs
    r.record("max", value.max)
    r.record("isUnlimited", value == Subscribers.Demand.unlimited)
}
