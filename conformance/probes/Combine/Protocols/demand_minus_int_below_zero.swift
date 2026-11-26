// SPDX-License-Identifier: Apache-2.0
// Unspecified: the page of this operator speaks of a negative demand, its in-place form of an adjustment to none.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_minus_int_below_zero(_ r: Recorder) {
    let lhs: Subscribers.Demand = .max(2)
    let rhs: Int = 5
    let result = lhs - rhs
    r.record("max", result.max)
    r.record("isUnlimited", result == Subscribers.Demand.unlimited)
}
