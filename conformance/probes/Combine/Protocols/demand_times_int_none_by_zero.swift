// SPDX-License-Identifier: Apache-2.0
// Bounds the ended calls (spec memo B13): none times zero.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_times_int_none_by_zero(_ r: Recorder) {
    let lhs: Subscribers.Demand = .none
    let rhs: Int = 0
    let result = lhs * rhs
    r.record("max", result.max)
    r.record("isUnlimited", result == Subscribers.Demand.unlimited)
}
