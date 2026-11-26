// SPDX-License-Identifier: Apache-2.0
// Subtracting one from the largest finite demand.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_minus_demand_largest(_ r: Recorder) {
    let lhs: Subscribers.Demand = .max(Int.max)
    let rhs: Subscribers.Demand = .max(1)
    let result = lhs - rhs
    r.record("max", result.max)
    r.record("isUnlimited", result == Subscribers.Demand.unlimited)
}
