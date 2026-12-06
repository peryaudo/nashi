// SPDX-License-Identifier: Apache-2.0
// Bounds the ended calls (spec memo B4): subtracting an equal demand in place.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_minus_assign_demand_equal_two(_ r: Recorder) {
    var value: Subscribers.Demand = .max(2)
    let rhs: Subscribers.Demand = .max(2)
    value -= rhs
    r.record("max", value.max)
    r.record("isUnlimited", value == Subscribers.Demand.unlimited)
}
