// SPDX-License-Identifier: Apache-2.0
// Adding unlimited in place gives unlimited.
// The public set observes the same behavior with other inputs in demand_plus_assign_demand_unlimited_right.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_plus_assign_demand_unlimited_right_other(_ r: Recorder) {
    var value: Subscribers.Demand = .none
    let rhs: Subscribers.Demand = .unlimited
    value += rhs
    r.record("max", value.max)
    r.record("isUnlimited", value == Subscribers.Demand.unlimited)
}
