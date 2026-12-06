// SPDX-License-Identifier: Apache-2.0
// Unspecified (spec memo N4): multiplying unlimited in place by minus one.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_times_assign_int_unlimited_by_negative_one(_ r: Recorder) {
    var value: Subscribers.Demand = .unlimited
    let rhs: Int = -1
    value *= rhs
    r.record("max", value.max)
    r.record("isUnlimited", value == Subscribers.Demand.unlimited)
}
