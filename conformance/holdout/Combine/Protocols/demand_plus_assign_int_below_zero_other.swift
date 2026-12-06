// SPDX-License-Identifier: Apache-2.0
// Adding in place a negative integer that goes below zero.
// The public set observes the same behavior with other inputs in demand_plus_assign_int_below_zero.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_plus_assign_int_below_zero_other(_ r: Recorder) {
    var value: Subscribers.Demand = .max(2)
    let rhs: Int = -5
    value += rhs
    r.record("max", value.max)
    r.record("isUnlimited", value == Subscribers.Demand.unlimited)
}
