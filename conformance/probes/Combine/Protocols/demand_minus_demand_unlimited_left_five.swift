// SPDX-License-Identifier: Apache-2.0
// Bounds the ended calls (spec memo B3): unlimited minus a larger finite demand.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_minus_demand_unlimited_left_five(_ r: Recorder) {
    let lhs: Subscribers.Demand = .unlimited
    let rhs: Subscribers.Demand = .max(5)
    let result = lhs - rhs
    r.record("max", result.max)
    r.record("isUnlimited", result == Subscribers.Demand.unlimited)
}
