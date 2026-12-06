// SPDX-License-Identifier: Apache-2.0
// Unspecified (spec memo N9): subtracting Int.min.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_minus_int_int_min_from_one(_ r: Recorder) {
    let lhs: Subscribers.Demand = .max(1)
    let rhs: Int = Int.min
    let result = lhs - rhs
    r.record("max", result.max)
    r.record("isUnlimited", result == Subscribers.Demand.unlimited)
}
