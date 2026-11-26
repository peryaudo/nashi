// SPDX-License-Identifier: Apache-2.0
// Adding an integer to a finite demand.
// The public set observes the same behavior with other inputs in demand_plus_int_finite.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_plus_int_finite_other(_ r: Recorder) {
    let lhs: Subscribers.Demand = .max(9)
    let rhs: Int = 6
    let result = lhs + rhs
    r.record("max", result.max)
    r.record("isUnlimited", result == Subscribers.Demand.unlimited)
}
