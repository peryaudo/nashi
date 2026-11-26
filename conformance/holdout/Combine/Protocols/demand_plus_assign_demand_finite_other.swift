// SPDX-License-Identifier: Apache-2.0
// Adding a finite demand in place.
// The public set observes the same behavior with other inputs in demand_plus_assign_demand_finite.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_plus_assign_demand_finite_other(_ r: Recorder) {
    var value: Subscribers.Demand = .max(7)
    let rhs: Subscribers.Demand = .max(1)
    value += rhs
    r.record("max", value.max)
    r.record("isUnlimited", value == Subscribers.Demand.unlimited)
}
