// SPDX-License-Identifier: Apache-2.0
// Bounds a recorded case (spec memo E13): multiplying in place by the nearest factor above zero.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_times_assign_int_three_by_one(_ r: Recorder) {
    var value: Subscribers.Demand = .max(3)
    let rhs: Int = 1
    value *= rhs
    r.record("max", value.max)
    r.record("isUnlimited", value == Subscribers.Demand.unlimited)
}
