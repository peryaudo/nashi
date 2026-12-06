// SPDX-License-Identifier: Apache-2.0
// Bounds the ended calls (spec memo B6): none minus a negative integer.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_minus_int_negative_from_none(_ r: Recorder) {
    let lhs: Subscribers.Demand = .none
    let rhs: Int = -1
    let result = lhs - rhs
    r.record("max", result.max)
    r.record("isUnlimited", result == Subscribers.Demand.unlimited)
}
