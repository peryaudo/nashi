// SPDX-License-Identifier: Apache-2.0
// Subtracting Int.min.
// The public set observes the same behavior with other inputs in demand_minus_int_int_min_from_one.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_minus_int_int_min_from_one_other(_ r: Recorder) {
    let lhs: Subscribers.Demand = .max(2)
    let rhs: Int = Int.min
    let result = lhs - rhs
    r.record("max", result.max)
    r.record("isUnlimited", result == Subscribers.Demand.unlimited)
}
