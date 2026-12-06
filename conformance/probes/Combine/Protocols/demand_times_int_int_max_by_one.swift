// SPDX-License-Identifier: Apache-2.0
// Bounds a recorded case (spec memo E15): the largest count times one.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_times_int_int_max_by_one(_ r: Recorder) {
    let lhs: Subscribers.Demand = .max(Int.max)
    let rhs: Int = 1
    let result = lhs * rhs
    r.record("max", result.max)
    r.record("isUnlimited", result == Subscribers.Demand.unlimited)
}
