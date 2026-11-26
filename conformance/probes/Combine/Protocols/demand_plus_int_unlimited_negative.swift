// SPDX-License-Identifier: Apache-2.0
// Unlimited plus a negative integer stays unlimited.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_plus_int_unlimited_negative(_ r: Recorder) {
    let lhs: Subscribers.Demand = .unlimited
    let rhs: Int = -4
    let result = lhs + rhs
    r.record("max", result.max)
    r.record("isUnlimited", result == Subscribers.Demand.unlimited)
}
