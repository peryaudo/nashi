// SPDX-License-Identifier: Apache-2.0
// Unspecified (spec memo N3): none times minus one.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_times_int_none_by_negative_one(_ r: Recorder) {
    let lhs: Subscribers.Demand = .none
    let rhs: Int = -1
    let result = lhs * rhs
    r.record("max", result.max)
    r.record("isUnlimited", result == Subscribers.Demand.unlimited)
}
