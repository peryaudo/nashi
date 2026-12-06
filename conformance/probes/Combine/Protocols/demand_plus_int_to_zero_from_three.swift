// SPDX-License-Identifier: Apache-2.0
// Bounds the ended calls (spec memo B9): adding a negative integer that leaves zero.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_plus_int_to_zero_from_three(_ r: Recorder) {
    let lhs: Subscribers.Demand = .max(3)
    let rhs: Int = -3
    let result = lhs + rhs
    r.record("max", result.max)
    r.record("isUnlimited", result == Subscribers.Demand.unlimited)
}
