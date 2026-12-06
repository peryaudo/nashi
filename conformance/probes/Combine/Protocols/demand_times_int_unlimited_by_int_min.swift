// SPDX-License-Identifier: Apache-2.0
// Unspecified (spec memo N4): unlimited times Int.min.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_times_int_unlimited_by_int_min(_ r: Recorder) {
    let lhs: Subscribers.Demand = .unlimited
    let rhs: Int = Int.min
    let result = lhs * rhs
    r.record("max", result.max)
    r.record("isUnlimited", result == Subscribers.Demand.unlimited)
}
