// SPDX-License-Identifier: Apache-2.0
// Adding a negative integer that leaves a positive count.
// The public set observes the same behavior with other inputs in demand_plus_int_negative.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_plus_int_negative_other(_ r: Recorder) {
    let lhs: Subscribers.Demand = .max(8)
    let rhs: Int = -3
    let result = lhs + rhs
    r.record("max", result.max)
    r.record("isUnlimited", result == Subscribers.Demand.unlimited)
}
