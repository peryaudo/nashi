// SPDX-License-Identifier: Apache-2.0
// Multiplying a finite demand by one.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_times_int_by_one(_ r: Recorder) {
    let lhs: Subscribers.Demand = .max(6)
    let rhs: Int = 1
    let result = lhs * rhs
    r.record("max", result.max)
    r.record("isUnlimited", result == Subscribers.Demand.unlimited)
}
