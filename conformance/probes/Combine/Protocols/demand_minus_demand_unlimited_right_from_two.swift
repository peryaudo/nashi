// SPDX-License-Identifier: Apache-2.0
// Bounds the ended calls (spec memo B2): a finite demand minus unlimited.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_minus_demand_unlimited_right_from_two(_ r: Recorder) {
    let lhs: Subscribers.Demand = .max(2)
    let rhs: Subscribers.Demand = .unlimited
    let result = lhs - rhs
    r.record("max", result.max)
    r.record("isUnlimited", result == Subscribers.Demand.unlimited)
}
