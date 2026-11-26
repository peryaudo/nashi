// SPDX-License-Identifier: Apache-2.0
// Subtracting an equal demand leaves none.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_minus_demand_equal(_ r: Recorder) {
    let lhs: Subscribers.Demand = .max(3)
    let rhs: Subscribers.Demand = .max(3)
    let result = lhs - rhs
    r.record("max", result.max)
    r.record("isUnlimited", result == Subscribers.Demand.unlimited)
}
