// SPDX-License-Identifier: Apache-2.0
// Bounds the ended calls (spec memo B4): subtracting a finite demand from unlimited in place.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_minus_assign_demand_unlimited_left_five(_ r: Recorder) {
    var value: Subscribers.Demand = .unlimited
    let rhs: Subscribers.Demand = .max(5)
    value -= rhs
    r.record("max", value.max)
    r.record("isUnlimited", value == Subscribers.Demand.unlimited)
}
