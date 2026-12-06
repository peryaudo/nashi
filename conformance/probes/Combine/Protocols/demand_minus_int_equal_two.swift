// SPDX-License-Identifier: Apache-2.0
// Bounds the ended calls (spec memo B5): a demand minus an equal integer.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_minus_int_equal_two(_ r: Recorder) {
    let lhs: Subscribers.Demand = .max(2)
    let rhs: Int = 2
    let result = lhs - rhs
    r.record("max", result.max)
    r.record("isUnlimited", result == Subscribers.Demand.unlimited)
}
