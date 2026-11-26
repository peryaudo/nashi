// SPDX-License-Identifier: Apache-2.0
// An in-place product beyond Int.max is unlimited.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_times_assign_int_overflow(_ r: Recorder) {
    var value: Subscribers.Demand = .max(Int.max)
    let rhs: Int = 3
    value *= rhs
    r.record("max", value.max)
    r.record("isUnlimited", value == Subscribers.Demand.unlimited)
}
