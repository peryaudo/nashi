// SPDX-License-Identifier: Apache-2.0
// Subtracting a larger demand in place is adjusted to none.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_minus_assign_demand_below_zero(_ r: Recorder) {
    var value: Subscribers.Demand = .max(2)
    let rhs: Subscribers.Demand = .max(5)
    value -= rhs
    r.record("max", value.max)
    r.record("isUnlimited", value == Subscribers.Demand.unlimited)
}
