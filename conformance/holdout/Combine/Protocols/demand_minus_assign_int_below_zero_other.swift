// SPDX-License-Identifier: Apache-2.0
// Subtracting a larger integer in place is adjusted to none.
// The public set observes the same behavior with other inputs in demand_minus_assign_int_below_zero.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_minus_assign_int_below_zero_other(_ r: Recorder) {
    var value: Subscribers.Demand = .max(4)
    let rhs: Int = 9
    value -= rhs
    r.record("max", value.max)
    r.record("isUnlimited", value == Subscribers.Demand.unlimited)
}
