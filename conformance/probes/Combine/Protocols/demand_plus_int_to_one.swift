// SPDX-License-Identifier: Apache-2.0
// Bounds the ended calls (spec memo B10): adding a negative integer that leaves one.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_plus_int_to_one(_ r: Recorder) {
    let lhs: Subscribers.Demand = .max(3)
    let rhs: Int = -2
    let result = lhs + rhs
    r.record("max", result.max)
    r.record("isUnlimited", result == Subscribers.Demand.unlimited)
}
