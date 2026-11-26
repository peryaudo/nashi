// SPDX-License-Identifier: Apache-2.0
// No demand minus unlimited is none.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_minus_demand_unlimited_right_from_none(_ r: Recorder) {
    let lhs: Subscribers.Demand = .none
    let rhs: Subscribers.Demand = .unlimited
    let result = lhs - rhs
    r.record("max", result.max)
    r.record("isUnlimited", result == Subscribers.Demand.unlimited)
}
