// SPDX-License-Identifier: Apache-2.0
// Unspecified (spec memo N2): multiplying in place a positive demand by minus one.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_times_assign_int_negative_one(_ r: Recorder) {
    var value: Subscribers.Demand = .max(3)
    let rhs: Int = -1
    value *= rhs
    r.record("max", value.max)
    r.record("isUnlimited", value == Subscribers.Demand.unlimited)
}
