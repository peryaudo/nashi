// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: an in-place sum of demands beyond Int.max.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_plus_assign_demand_overflow(_ r: Recorder) {
    var value: Subscribers.Demand = .max(Int.max)
    let rhs: Subscribers.Demand = .max(2)
    value += rhs
    r.record("max", value.max)
    r.record("isUnlimited", value == Subscribers.Demand.unlimited)
}
