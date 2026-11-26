// SPDX-License-Identifier: Apache-2.0
// Unlimited plus a finite demand stays unlimited.
// The public set observes the same behavior with other inputs in demand_plus_demand_unlimited_left.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_plus_demand_unlimited_left_other(_ r: Recorder) {
    let lhs: Subscribers.Demand = .unlimited
    let rhs: Subscribers.Demand = .max(7)
    let result = lhs + rhs
    r.record("max", result.max)
    r.record("isUnlimited", result == Subscribers.Demand.unlimited)
}
