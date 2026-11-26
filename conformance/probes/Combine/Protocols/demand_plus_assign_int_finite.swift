// SPDX-License-Identifier: Apache-2.0
// Adding an integer in place.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_plus_assign_int_finite(_ r: Recorder) {
    var value: Subscribers.Demand = .max(2)
    let rhs: Int = 3
    value += rhs
    r.record("max", value.max)
    r.record("isUnlimited", value == Subscribers.Demand.unlimited)
}
