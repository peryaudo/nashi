// SPDX-License-Identifier: Apache-2.0
// Adding zero in place leaves the demand.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_plus_assign_int_zero(_ r: Recorder) {
    var value: Subscribers.Demand = .max(4)
    let rhs: Int = 0
    value += rhs
    r.record("max", value.max)
    r.record("isUnlimited", value == Subscribers.Demand.unlimited)
}
