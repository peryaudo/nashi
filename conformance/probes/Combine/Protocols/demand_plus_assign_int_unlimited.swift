// SPDX-License-Identifier: Apache-2.0
// Adding an integer to unlimited in place stays unlimited.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_plus_assign_int_unlimited(_ r: Recorder) {
    var value: Subscribers.Demand = .unlimited
    let rhs: Int = 1
    value += rhs
    r.record("max", value.max)
    r.record("isUnlimited", value == Subscribers.Demand.unlimited)
}
