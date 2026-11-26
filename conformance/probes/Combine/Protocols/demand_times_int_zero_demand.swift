// SPDX-License-Identifier: Apache-2.0
// Multiplying no demand by an integer.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_times_int_zero_demand(_ r: Recorder) {
    let lhs: Subscribers.Demand = .none
    let rhs: Int = 5
    let result = lhs * rhs
    r.record("max", result.max)
    r.record("isUnlimited", result == Subscribers.Demand.unlimited)
}
