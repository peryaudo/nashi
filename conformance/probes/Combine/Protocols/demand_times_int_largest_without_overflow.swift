// SPDX-License-Identifier: Apache-2.0
// The largest product by two that is not beyond Int.max.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_times_int_largest_without_overflow(_ r: Recorder) {
    let lhs: Subscribers.Demand = .max(Int.max / 2)
    let rhs: Int = 2
    let result = lhs * rhs
    r.record("max", result.max)
    r.record("isUnlimited", result == Subscribers.Demand.unlimited)
}
