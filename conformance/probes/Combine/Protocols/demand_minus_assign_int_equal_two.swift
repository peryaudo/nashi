// SPDX-License-Identifier: Apache-2.0
// Bounds the ended calls (spec memo B8): subtracting an equal integer in place.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_minus_assign_int_equal_two(_ r: Recorder) {
    var value: Subscribers.Demand = .max(2)
    let rhs: Int = 2
    value -= rhs
    r.record("max", value.max)
    r.record("isUnlimited", value == Subscribers.Demand.unlimited)
}
