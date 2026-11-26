// SPDX-License-Identifier: Apache-2.0
// Subtracting unlimited in place gives none.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_minus_assign_demand_unlimited_right(_ r: Recorder) {
    var value: Subscribers.Demand = .max(4)
    let rhs: Subscribers.Demand = .unlimited
    value -= rhs
    r.record("max", value.max)
    r.record("isUnlimited", value == Subscribers.Demand.unlimited)
}
