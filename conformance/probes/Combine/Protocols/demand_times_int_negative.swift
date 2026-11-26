// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: multiplying a demand by a negative integer.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_times_int_negative(_ r: Recorder) {
    let lhs: Subscribers.Demand = .max(3)
    let rhs: Int = -1
    let result = lhs * rhs
    r.record("max", result.max)
    r.record("isUnlimited", result == Subscribers.Demand.unlimited)
}
