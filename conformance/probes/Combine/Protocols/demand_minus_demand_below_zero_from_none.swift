// SPDX-License-Identifier: Apache-2.0
// Subtracting from no demand is adjusted to none.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_minus_demand_below_zero_from_none(_ r: Recorder) {
    let lhs: Subscribers.Demand = .none
    let rhs: Subscribers.Demand = .max(1)
    let result = lhs - rhs
    r.record("max", result.max)
    r.record("isUnlimited", result == Subscribers.Demand.unlimited)
}
