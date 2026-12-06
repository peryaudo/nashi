// SPDX-License-Identifier: Apache-2.0
// Bounds the ended calls (spec memo B9): adding a negative integer that leaves zero.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_plus_int_to_zero_from_one(_ r: Recorder) {
    let lhs: Subscribers.Demand = .max(1)
    let rhs: Int = -1
    let result = lhs + rhs
    r.record("max", result.max)
    r.record("isUnlimited", result == Subscribers.Demand.unlimited)
}
