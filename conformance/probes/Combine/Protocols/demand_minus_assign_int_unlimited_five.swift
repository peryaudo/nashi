// SPDX-License-Identifier: Apache-2.0
// Bounds the ended calls (spec memo B8): subtracting an integer from unlimited in place.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_minus_assign_int_unlimited_five(_ r: Recorder) {
    var value: Subscribers.Demand = .unlimited
    let rhs: Int = 5
    value -= rhs
    r.record("max", value.max)
    r.record("isUnlimited", value == Subscribers.Demand.unlimited)
}
