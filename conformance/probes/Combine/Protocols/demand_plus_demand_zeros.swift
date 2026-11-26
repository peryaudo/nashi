// SPDX-License-Identifier: Apache-2.0
// Adding two zero demands.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_plus_demand_zeros(_ r: Recorder) {
    let lhs: Subscribers.Demand = .none
    let rhs: Subscribers.Demand = .max(0)
    let result = lhs + rhs
    r.record("max", result.max)
    r.record("isUnlimited", result == Subscribers.Demand.unlimited)
}
