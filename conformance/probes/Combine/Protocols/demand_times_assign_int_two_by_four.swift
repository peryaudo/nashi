// SPDX-License-Identifier: Apache-2.0
// Bounds a recorded case (spec memo E14): multiplying in place by the factor with its sign turned.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_times_assign_int_two_by_four(_ r: Recorder) {
    var value: Subscribers.Demand = .max(2)
    let rhs: Int = 4
    value *= rhs
    r.record("max", value.max)
    r.record("isUnlimited", value == Subscribers.Demand.unlimited)
}
