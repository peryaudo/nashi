// SPDX-License-Identifier: Apache-2.0
// A finite demand minus unlimited is none.
// The public set observes the same behavior with other inputs in demand_minus_demand_unlimited_right.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_minus_demand_unlimited_right_other(_ r: Recorder) {
    let lhs: Subscribers.Demand = .max(77)
    let rhs: Subscribers.Demand = .unlimited
    let result = lhs - rhs
    r.record("max", result.max)
    r.record("isUnlimited", result == Subscribers.Demand.unlimited)
}
