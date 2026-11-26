// SPDX-License-Identifier: Apache-2.0
// A product beyond Int.max is unlimited.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_times_int_overflow(_ r: Recorder) {
    let lhs: Subscribers.Demand = .max(Int.max)
    let rhs: Int = 2
    let result = lhs * rhs
    r.record("max", result.max)
    r.record("isUnlimited", result == Subscribers.Demand.unlimited)
}
