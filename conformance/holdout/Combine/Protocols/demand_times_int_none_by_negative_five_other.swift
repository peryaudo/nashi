// SPDX-License-Identifier: Apache-2.0
// None times a negative integer.
// The public set observes the same behavior with other inputs in demand_times_int_none_by_negative_five.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_times_int_none_by_negative_five_other(_ r: Recorder) {
    let lhs: Subscribers.Demand = .none
    let rhs: Int = -2
    let result = lhs * rhs
    r.record("max", result.max)
    r.record("isUnlimited", result == Subscribers.Demand.unlimited)
}
