// SPDX-License-Identifier: Apache-2.0
// Subtracting a larger integer in place is adjusted to none.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_minus_assign_int_below_zero(_ r: Recorder) {
    var value: Subscribers.Demand = .max(2)
    let rhs: Int = 5
    value -= rhs
    r.record("max", value.max)
    r.record("isUnlimited", value == Subscribers.Demand.unlimited)
}
