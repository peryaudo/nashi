// SPDX-License-Identifier: Apache-2.0
// Unspecified (spec memo N1): adding in place a negative integer that goes below zero.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_plus_assign_int_below_zero(_ r: Recorder) {
    var value: Subscribers.Demand = .max(1)
    let rhs: Int = -3
    value += rhs
    r.record("max", value.max)
    r.record("isUnlimited", value == Subscribers.Demand.unlimited)
}
