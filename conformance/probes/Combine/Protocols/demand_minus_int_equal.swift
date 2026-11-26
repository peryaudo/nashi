// SPDX-License-Identifier: Apache-2.0
// Subtracting an equal integer leaves none.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_minus_int_equal(_ r: Recorder) {
    let lhs: Subscribers.Demand = .max(3)
    let rhs: Int = 3
    let result = lhs - rhs
    r.record("max", result.max)
    r.record("isUnlimited", result == Subscribers.Demand.unlimited)
}
