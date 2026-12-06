// SPDX-License-Identifier: Apache-2.0
// A demand minus a negative integer.
// The public set observes the same behavior with other inputs in demand_minus_int_negative_from_two.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_minus_int_negative_from_two_other(_ r: Recorder) {
    let lhs: Subscribers.Demand = .max(4)
    let rhs: Int = -6
    let result = lhs - rhs
    r.record("max", result.max)
    r.record("isUnlimited", result == Subscribers.Demand.unlimited)
}
