// SPDX-License-Identifier: Apache-2.0
// Subtracting from unlimited in place stays unlimited.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_minus_assign_demand_unlimited_left(_ r: Recorder) {
    var value: Subscribers.Demand = .unlimited
    let rhs: Subscribers.Demand = .max(9)
    value -= rhs
    r.record("max", value.max)
    r.record("isUnlimited", value == Subscribers.Demand.unlimited)
}
