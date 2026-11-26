// SPDX-License-Identifier: Apache-2.0
// Subtracting a larger demand is adjusted to none.
// The public set observes the same behavior with other inputs in demand_minus_demand_below_zero.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_minus_demand_below_zero_other(_ r: Recorder) {
    let lhs: Subscribers.Demand = .max(1)
    let rhs: Subscribers.Demand = .max(100)
    let result = lhs - rhs
    r.record("max", result.max)
    r.record("isUnlimited", result == Subscribers.Demand.unlimited)
}
