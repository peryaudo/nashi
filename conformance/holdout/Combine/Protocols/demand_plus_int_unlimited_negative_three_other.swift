// SPDX-License-Identifier: Apache-2.0
// Unlimited plus a negative integer.
// The public set observes the same behavior with other inputs in demand_plus_int_unlimited_negative_three.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_plus_int_unlimited_negative_three_other(_ r: Recorder) {
    let lhs: Subscribers.Demand = .unlimited
    let rhs: Int = -10
    let result = lhs + rhs
    r.record("max", result.max)
    r.record("isUnlimited", result == Subscribers.Demand.unlimited)
}
