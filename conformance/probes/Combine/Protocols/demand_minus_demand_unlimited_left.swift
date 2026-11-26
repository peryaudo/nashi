// SPDX-License-Identifier: Apache-2.0
// Unlimited minus a finite demand stays unlimited.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_minus_demand_unlimited_left(_ r: Recorder) {
    let lhs: Subscribers.Demand = .unlimited
    let rhs: Subscribers.Demand = .max(3)
    let result = lhs - rhs
    r.record("max", result.max)
    r.record("isUnlimited", result == Subscribers.Demand.unlimited)
}
