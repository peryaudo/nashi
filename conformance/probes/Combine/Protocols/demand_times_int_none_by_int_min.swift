// SPDX-License-Identifier: Apache-2.0
// Unspecified (spec memo N3): none times Int.min.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_times_int_none_by_int_min(_ r: Recorder) {
    let lhs: Subscribers.Demand = .none
    let rhs: Int = Int.min
    let result = lhs * rhs
    r.record("max", result.max)
    r.record("isUnlimited", result == Subscribers.Demand.unlimited)
}
