// SPDX-License-Identifier: Apache-2.0
// Subtracting a smaller finite demand.
// The public set observes the same behavior with other inputs in demand_minus_demand_finite.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_minus_demand_finite_other(_ r: Recorder) {
    let lhs: Subscribers.Demand = .max(9)
    let rhs: Subscribers.Demand = .max(4)
    let result = lhs - rhs
    r.record("max", result.max)
    r.record("isUnlimited", result == Subscribers.Demand.unlimited)
}
