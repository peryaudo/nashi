// SPDX-License-Identifier: Apache-2.0
// Bounds the ended calls (spec memo B12): a demand times one.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_times_int_three_by_one(_ r: Recorder) {
    let lhs: Subscribers.Demand = .max(3)
    let rhs: Int = 1
    let result = lhs * rhs
    r.record("max", result.max)
    r.record("isUnlimited", result == Subscribers.Demand.unlimited)
}
