// SPDX-License-Identifier: Apache-2.0
// Bounds the ended calls (spec memo B11): unlimited plus a negative integer.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_plus_int_unlimited_negative_three(_ r: Recorder) {
    let lhs: Subscribers.Demand = .unlimited
    let rhs: Int = -3
    let result = lhs + rhs
    r.record("max", result.max)
    r.record("isUnlimited", result == Subscribers.Demand.unlimited)
}
