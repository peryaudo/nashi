// SPDX-License-Identifier: Apache-2.0
// Adding two finite demands gives the sum.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_plus_demand_finite(_ r: Recorder) {
    let lhs: Subscribers.Demand = .max(2)
    let rhs: Subscribers.Demand = .max(3)
    let result = lhs + rhs
    r.record("max", result.max)
    r.record("isUnlimited", result == Subscribers.Demand.unlimited)
}
