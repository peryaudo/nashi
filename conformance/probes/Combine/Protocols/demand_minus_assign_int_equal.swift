// SPDX-License-Identifier: Apache-2.0
// Subtracting an equal integer in place leaves none.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_minus_assign_int_equal(_ r: Recorder) {
    var value: Subscribers.Demand = .max(1)
    let rhs: Int = 1
    value -= rhs
    r.record("max", value.max)
    r.record("isUnlimited", value == Subscribers.Demand.unlimited)
}
