// SPDX-License-Identifier: Apache-2.0
// Bounds the ended calls (spec memo B6): a demand minus a negative integer.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_minus_int_negative_from_two(_ r: Recorder) {
    let lhs: Subscribers.Demand = .max(2)
    let rhs: Int = -5
    let result = lhs - rhs
    r.record("max", result.max)
    r.record("isUnlimited", result == Subscribers.Demand.unlimited)
}
