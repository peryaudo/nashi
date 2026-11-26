// SPDX-License-Identifier: Apache-2.0
// The smallest product by two that is beyond Int.max.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_times_int_overflow_just(_ r: Recorder) {
    let lhs: Subscribers.Demand = .max(Int.max / 2 + 1)
    let rhs: Int = 2
    let result = lhs * rhs
    r.record("max", result.max)
    r.record("isUnlimited", result == Subscribers.Demand.unlimited)
}
