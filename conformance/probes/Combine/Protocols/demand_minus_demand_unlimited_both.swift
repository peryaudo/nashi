// SPDX-License-Identifier: Apache-2.0
// Unlimited minus unlimited stays unlimited.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_minus_demand_unlimited_both(_ r: Recorder) {
    let lhs: Subscribers.Demand = .unlimited
    let rhs: Subscribers.Demand = .unlimited
    let result = lhs - rhs
    r.record("max", result.max)
    r.record("isUnlimited", result == Subscribers.Demand.unlimited)
}
