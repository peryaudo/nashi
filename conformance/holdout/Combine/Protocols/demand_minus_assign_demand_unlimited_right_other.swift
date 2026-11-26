// SPDX-License-Identifier: Apache-2.0
// Subtracting unlimited in place gives none.
// The public set observes the same behavior with other inputs in demand_minus_assign_demand_unlimited_right.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_minus_assign_demand_unlimited_right_other(_ r: Recorder) {
    var value: Subscribers.Demand = .max(31)
    let rhs: Subscribers.Demand = .unlimited
    value -= rhs
    r.record("max", value.max)
    r.record("isUnlimited", value == Subscribers.Demand.unlimited)
}
