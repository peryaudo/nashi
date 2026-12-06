// SPDX-License-Identifier: Apache-2.0
// Bounds the ended calls (spec memo B4): subtracting none from none in place.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_minus_assign_demand_none_none(_ r: Recorder) {
    var value: Subscribers.Demand = .none
    let rhs: Subscribers.Demand = .none
    value -= rhs
    r.record("max", value.max)
    r.record("isUnlimited", value == Subscribers.Demand.unlimited)
}
