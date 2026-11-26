// SPDX-License-Identifier: Apache-2.0
// Subtracting a smaller demand in place.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_minus_assign_demand_finite(_ r: Recorder) {
    var value: Subscribers.Demand = .max(5)
    let rhs: Subscribers.Demand = .max(2)
    value -= rhs
    r.record("max", value.max)
    r.record("isUnlimited", value == Subscribers.Demand.unlimited)
}
