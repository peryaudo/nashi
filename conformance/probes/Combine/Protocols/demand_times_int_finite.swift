// SPDX-License-Identifier: Apache-2.0
// Multiplying a finite demand by an integer.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_times_int_finite(_ r: Recorder) {
    let lhs: Subscribers.Demand = .max(3)
    let rhs: Int = 4
    let result = lhs * rhs
    r.record("max", result.max)
    r.record("isUnlimited", result == Subscribers.Demand.unlimited)
}
