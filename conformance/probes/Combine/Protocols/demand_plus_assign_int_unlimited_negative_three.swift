// SPDX-License-Identifier: Apache-2.0
// Bounds a recorded case (spec memo E11): adding a negative integer in place to unlimited.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_plus_assign_int_unlimited_negative_three(_ r: Recorder) {
    var value: Subscribers.Demand = .unlimited
    let rhs: Int = -3
    value += rhs
    r.record("max", value.max)
    r.record("isUnlimited", value == Subscribers.Demand.unlimited)
}
