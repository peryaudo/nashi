// SPDX-License-Identifier: Apache-2.0
// A sum of two demands beyond Int.max.
// The public set observes the same behavior with other inputs in demand_plus_demand_overflow.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_plus_demand_overflow_other(_ r: Recorder) {
    let lhs: Subscribers.Demand = .max(Int.max - 1)
    let rhs: Subscribers.Demand = .max(5)
    let result = lhs + rhs
    r.record("max", result.max)
    r.record("isUnlimited", result == Subscribers.Demand.unlimited)
}
