// SPDX-License-Identifier: Apache-2.0
// A product beyond Int.max is unlimited.
// The public set observes the same behavior with other inputs in demand_times_int_overflow.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_times_int_overflow_other(_ r: Recorder) {
    let lhs: Subscribers.Demand = .max(1 << 40)
    let rhs: Int = 1 << 40
    let result = lhs * rhs
    r.record("max", result.max)
    r.record("isUnlimited", result == Subscribers.Demand.unlimited)
}
