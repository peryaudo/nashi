// SPDX-License-Identifier: Apache-2.0
// Unspecified (spec memo N9): subtracting in place a negative integer past Int.max.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_minus_assign_int_negative_past_int_max(_ r: Recorder) {
    var value: Subscribers.Demand = .max(Int.max)
    let rhs: Int = -1
    value -= rhs
    r.record("max", value.max)
    r.record("isUnlimited", value == Subscribers.Demand.unlimited)
}
