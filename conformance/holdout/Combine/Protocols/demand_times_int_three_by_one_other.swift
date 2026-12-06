// SPDX-License-Identifier: Apache-2.0
// A demand times one.
// The public set observes the same behavior with other inputs in demand_times_int_three_by_one.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_times_int_three_by_one_other(_ r: Recorder) {
    let lhs: Subscribers.Demand = .max(8)
    let rhs: Int = 1
    let result = lhs * rhs
    r.record("max", result.max)
    r.record("isUnlimited", result == Subscribers.Demand.unlimited)
}
