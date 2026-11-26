// SPDX-License-Identifier: Apache-2.0
// Subtracting a smaller integer.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_minus_int_finite(_ r: Recorder) {
    let lhs: Subscribers.Demand = .max(5)
    let rhs: Int = 2
    let result = lhs - rhs
    r.record("max", result.max)
    r.record("isUnlimited", result == Subscribers.Demand.unlimited)
}
