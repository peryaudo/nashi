// SPDX-License-Identifier: Apache-2.0
// Adding unlimited in place gives unlimited.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_plus_assign_demand_unlimited_right(_ r: Recorder) {
    var value: Subscribers.Demand = .max(4)
    let rhs: Subscribers.Demand = .unlimited
    value += rhs
    r.record("max", value.max)
    r.record("isUnlimited", value == Subscribers.Demand.unlimited)
}
