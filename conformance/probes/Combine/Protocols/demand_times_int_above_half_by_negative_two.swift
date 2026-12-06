// SPDX-License-Identifier: Apache-2.0
// Bounds a recorded case (spec memo E17): a negative product one step below Int.min.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_times_int_above_half_by_negative_two(_ r: Recorder) {
    let lhs: Subscribers.Demand = .max(Int.max / 2 + 2)
    let rhs: Int = -2
    let result = lhs * rhs
    r.record("max", result.max)
    r.record("isUnlimited", result == Subscribers.Demand.unlimited)
}
