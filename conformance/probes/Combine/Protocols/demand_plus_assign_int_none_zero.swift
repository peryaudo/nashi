// SPDX-License-Identifier: Apache-2.0
// Bounds a recorded case (spec memo E12): adding zero in place to none.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_plus_assign_int_none_zero(_ r: Recorder) {
    var value: Subscribers.Demand = .none
    let rhs: Int = 0
    value += rhs
    r.record("max", value.max)
    r.record("isUnlimited", value == Subscribers.Demand.unlimited)
}
