// SPDX-License-Identifier: Apache-2.0
// Multiplying a finite demand by zero.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_times_int_by_zero(_ r: Recorder) {
    let lhs: Subscribers.Demand = .max(3)
    let rhs: Int = 0
    let result = lhs * rhs
    r.record("max", result.max)
    r.record("isUnlimited", result == Subscribers.Demand.unlimited)
}
