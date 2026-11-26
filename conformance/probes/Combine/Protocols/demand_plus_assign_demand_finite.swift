// SPDX-License-Identifier: Apache-2.0
// Adding a finite demand in place.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_plus_assign_demand_finite(_ r: Recorder) {
    var value: Subscribers.Demand = .max(2)
    let rhs: Subscribers.Demand = .max(3)
    value += rhs
    r.record("max", value.max)
    r.record("isUnlimited", value == Subscribers.Demand.unlimited)
}
