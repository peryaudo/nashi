// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: a demand plus an integer beyond Int.max.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_plus_int_overflow(_ r: Recorder) {
    let lhs: Subscribers.Demand = .max(Int.max)
    let rhs: Int = 1
    let result = lhs + rhs
    r.record("max", result.max)
    r.record("isUnlimited", result == Subscribers.Demand.unlimited)
}
