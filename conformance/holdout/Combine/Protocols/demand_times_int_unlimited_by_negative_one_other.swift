// SPDX-License-Identifier: Apache-2.0
// Unlimited times a negative integer.
// The public set observes the same behavior with other inputs in demand_times_int_unlimited_by_negative_one.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_times_int_unlimited_by_negative_one_other(_ r: Recorder) {
    let lhs: Subscribers.Demand = .unlimited
    let rhs: Int = -7
    let result = lhs * rhs
    r.record("max", result.max)
    r.record("isUnlimited", result == Subscribers.Demand.unlimited)
}
