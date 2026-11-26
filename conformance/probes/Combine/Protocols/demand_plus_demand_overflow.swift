// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: a sum of two demands beyond Int.max.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_plus_demand_overflow(_ r: Recorder) {
    let lhs: Subscribers.Demand = .max(Int.max)
    let rhs: Subscribers.Demand = .max(1)
    let result = lhs + rhs
    r.record("max", result.max)
    r.record("isUnlimited", result == Subscribers.Demand.unlimited)
}
