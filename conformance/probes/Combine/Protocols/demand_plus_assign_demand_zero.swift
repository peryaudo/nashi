// SPDX-License-Identifier: Apache-2.0
// Adding no demand in place leaves the demand.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_plus_assign_demand_zero(_ r: Recorder) {
    var value: Subscribers.Demand = .max(4)
    let rhs: Subscribers.Demand = .none
    value += rhs
    r.record("max", value.max)
    r.record("isUnlimited", value == Subscribers.Demand.unlimited)
}
