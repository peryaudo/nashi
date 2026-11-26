// SPDX-License-Identifier: Apache-2.0
// Subtracting an integer from unlimited in place stays unlimited.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_minus_assign_int_unlimited(_ r: Recorder) {
    var value: Subscribers.Demand = .unlimited
    let rhs: Int = 3
    value -= rhs
    r.record("max", value.max)
    r.record("isUnlimited", value == Subscribers.Demand.unlimited)
}
