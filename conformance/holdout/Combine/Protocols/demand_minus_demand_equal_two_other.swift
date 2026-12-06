// SPDX-License-Identifier: Apache-2.0
// A demand minus an equal demand leaves zero.
// The public set observes the same behavior with other inputs in demand_minus_demand_equal_two.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_minus_demand_equal_two_other(_ r: Recorder) {
    let lhs: Subscribers.Demand = .max(7)
    let rhs: Subscribers.Demand = .max(7)
    let result = lhs - rhs
    r.record("max", result.max)
    r.record("isUnlimited", result == Subscribers.Demand.unlimited)
}
