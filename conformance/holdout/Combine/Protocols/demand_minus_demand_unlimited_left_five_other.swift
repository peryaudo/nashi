// SPDX-License-Identifier: Apache-2.0
// Unlimited minus a finite demand.
// The public set observes the same behavior with other inputs in demand_minus_demand_unlimited_left_five.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_minus_demand_unlimited_left_five_other(_ r: Recorder) {
    let lhs: Subscribers.Demand = .unlimited
    let rhs: Subscribers.Demand = .max(40)
    let result = lhs - rhs
    r.record("max", result.max)
    r.record("isUnlimited", result == Subscribers.Demand.unlimited)
}
