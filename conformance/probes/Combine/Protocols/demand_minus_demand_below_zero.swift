// SPDX-License-Identifier: Apache-2.0
// Subtracting a larger demand is adjusted to none.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_minus_demand_below_zero(_ r: Recorder) {
    let lhs: Subscribers.Demand = .max(2)
    let rhs: Subscribers.Demand = .max(5)
    let result = lhs - rhs
    r.record("max", result.max)
    r.record("isUnlimited", result == Subscribers.Demand.unlimited)
}
