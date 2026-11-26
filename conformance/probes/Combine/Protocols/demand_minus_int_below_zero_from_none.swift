// SPDX-License-Identifier: Apache-2.0
// Unspecified: subtracting an integer from no demand.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_minus_int_below_zero_from_none(_ r: Recorder) {
    let lhs: Subscribers.Demand = .none
    let rhs: Int = 1
    let result = lhs - rhs
    r.record("max", result.max)
    r.record("isUnlimited", result == Subscribers.Demand.unlimited)
}
