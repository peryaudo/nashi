// SPDX-License-Identifier: Apache-2.0
// Multiplying in place by zero.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_times_assign_int_by_zero(_ r: Recorder) {
    var value: Subscribers.Demand = .max(3)
    let rhs: Int = 0
    value *= rhs
    r.record("max", value.max)
    r.record("isUnlimited", value == Subscribers.Demand.unlimited)
}
