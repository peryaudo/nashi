// SPDX-License-Identifier: Apache-2.0
// Unspecified (spec memo N5): a negative product of exactly Int.min.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_times_int_half_by_negative_two(_ r: Recorder) {
    let lhs: Subscribers.Demand = .max(Int.max / 2 + 1)
    let rhs: Int = -2
    let result = lhs * rhs
    r.record("max", result.max)
    r.record("isUnlimited", result == Subscribers.Demand.unlimited)
}
