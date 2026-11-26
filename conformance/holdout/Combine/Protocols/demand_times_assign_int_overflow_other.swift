// SPDX-License-Identifier: Apache-2.0
// An in-place product beyond Int.max is unlimited.
// The public set observes the same behavior with other inputs in demand_times_assign_int_overflow.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_times_assign_int_overflow_other(_ r: Recorder) {
    var value: Subscribers.Demand = .max(1 << 62)
    let rhs: Int = 4
    value *= rhs
    r.record("max", value.max)
    r.record("isUnlimited", value == Subscribers.Demand.unlimited)
}
