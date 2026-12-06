// SPDX-License-Identifier: Apache-2.0
// Unspecified (spec memo N9): subtracting a negative integer past Int.max.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_minus_int_negative_past_int_max(_ r: Recorder) {
    let lhs: Subscribers.Demand = .max(Int.max)
    let rhs: Int = -1
    let result = lhs - rhs
    r.record("max", result.max)
    r.record("isUnlimited", result == Subscribers.Demand.unlimited)
}
