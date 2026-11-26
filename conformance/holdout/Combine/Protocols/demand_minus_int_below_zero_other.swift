// SPDX-License-Identifier: Apache-2.0
// Subtracting a larger integer.
// The public set observes the same behavior with other inputs in demand_minus_int_below_zero.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_minus_int_below_zero_other(_ r: Recorder) {
    let lhs: Subscribers.Demand = .max(3)
    let rhs: Int = 10
    let result = lhs - rhs
    r.record("max", result.max)
    r.record("isUnlimited", result == Subscribers.Demand.unlimited)
}
