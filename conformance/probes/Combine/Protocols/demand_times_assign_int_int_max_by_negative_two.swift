// SPDX-License-Identifier: Apache-2.0
// Unspecified (spec memo N5): a negative product below Int.min, in place.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_times_assign_int_int_max_by_negative_two(_ r: Recorder) {
    var value: Subscribers.Demand = .max(Int.max)
    let rhs: Int = -2
    value *= rhs
    r.record("max", value.max)
    r.record("isUnlimited", value == Subscribers.Demand.unlimited)
}
