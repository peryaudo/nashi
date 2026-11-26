// SPDX-License-Identifier: Apache-2.0
// Adding an integer in place.
// The public set observes the same behavior with other inputs in demand_plus_assign_int_finite.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_plus_assign_int_finite_other(_ r: Recorder) {
    var value: Subscribers.Demand = .max(6)
    let rhs: Int = 6
    value += rhs
    r.record("max", value.max)
    r.record("isUnlimited", value == Subscribers.Demand.unlimited)
}
