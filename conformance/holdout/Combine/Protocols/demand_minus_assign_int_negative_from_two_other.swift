// SPDX-License-Identifier: Apache-2.0
// Subtracting a negative integer in place.
// The public set observes the same behavior with other inputs in demand_minus_assign_int_negative_from_two.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_minus_assign_int_negative_from_two_other(_ r: Recorder) {
    var value: Subscribers.Demand = .max(3)
    let rhs: Int = -4
    value -= rhs
    r.record("max", value.max)
    r.record("isUnlimited", value == Subscribers.Demand.unlimited)
}
