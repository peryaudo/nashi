// SPDX-License-Identifier: Apache-2.0
// Unspecified (spec memo N1): adding in place a negative integer to none.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_plus_assign_int_below_zero_from_none(_ r: Recorder) {
    var value: Subscribers.Demand = .none
    let rhs: Int = -1
    value += rhs
    r.record("max", value.max)
    r.record("isUnlimited", value == Subscribers.Demand.unlimited)
}
