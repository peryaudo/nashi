// SPDX-License-Identifier: Apache-2.0
// Unlimited times zero: the documentation says any product with unlimited is unlimited.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_times_int_unlimited_by_zero(_ r: Recorder) {
    let lhs: Subscribers.Demand = .unlimited
    let rhs: Int = 0
    let result = lhs * rhs
    r.record("max", result.max)
    r.record("isUnlimited", result == Subscribers.Demand.unlimited)
}
