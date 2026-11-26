// SPDX-License-Identifier: Apache-2.0
// Unlimited minus an integer stays unlimited.
// The public set observes the same behavior with other inputs in demand_minus_int_unlimited.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_minus_int_unlimited_other(_ r: Recorder) {
    let lhs: Subscribers.Demand = .unlimited
    let rhs: Int = 1000
    let result = lhs - rhs
    r.record("max", result.max)
    r.record("isUnlimited", result == Subscribers.Demand.unlimited)
}
