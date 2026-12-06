// SPDX-License-Identifier: Apache-2.0
// Bounds the ended calls (spec memo B7): unlimited minus an integer.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_minus_int_unlimited_five(_ r: Recorder) {
    let lhs: Subscribers.Demand = .unlimited
    let rhs: Int = 5
    let result = lhs - rhs
    r.record("max", result.max)
    r.record("isUnlimited", result == Subscribers.Demand.unlimited)
}
