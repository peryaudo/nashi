// SPDX-License-Identifier: Apache-2.0
// Subtracting an equal demand in place.
// The public set observes the same behavior with other inputs in demand_minus_assign_demand_equal_two.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_minus_assign_demand_equal_two_other(_ r: Recorder) {
    var value: Subscribers.Demand = .max(6)
    let rhs: Subscribers.Demand = .max(6)
    value -= rhs
    r.record("max", value.max)
    r.record("isUnlimited", value == Subscribers.Demand.unlimited)
}
