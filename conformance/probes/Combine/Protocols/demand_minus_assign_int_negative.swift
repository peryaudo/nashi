// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: subtracting a negative integer in place.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_minus_assign_int_negative(_ r: Recorder) {
    var value: Subscribers.Demand = .max(5)
    let rhs: Int = -2
    value -= rhs
    r.record("max", value.max)
    r.record("isUnlimited", value == Subscribers.Demand.unlimited)
}
