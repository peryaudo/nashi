// SPDX-License-Identifier: Apache-2.0
// Multiplying a finite demand by an integer.
// The public set observes the same behavior with other inputs in demand_times_int_finite.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_times_int_finite_other(_ r: Recorder) {
    let lhs: Subscribers.Demand = .max(5)
    let rhs: Int = 7
    let result = lhs * rhs
    r.record("max", result.max)
    r.record("isUnlimited", result == Subscribers.Demand.unlimited)
}
