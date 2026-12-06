// SPDX-License-Identifier: Apache-2.0
// A demand minus an equal integer.
// The public set observes the same behavior with other inputs in demand_minus_int_equal_two.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_minus_int_equal_two_other(_ r: Recorder) {
    let lhs: Subscribers.Demand = .max(9)
    let rhs: Int = 9
    let result = lhs - rhs
    r.record("max", result.max)
    r.record("isUnlimited", result == Subscribers.Demand.unlimited)
}
