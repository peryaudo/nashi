// SPDX-License-Identifier: Apache-2.0
// Unspecified (spec memo N2): multiplying in place a positive demand by a negative integer.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_times_assign_int_negative_four(_ r: Recorder) {
    var value: Subscribers.Demand = .max(2)
    let rhs: Int = -4
    value *= rhs
    r.record("max", value.max)
    r.record("isUnlimited", value == Subscribers.Demand.unlimited)
}
