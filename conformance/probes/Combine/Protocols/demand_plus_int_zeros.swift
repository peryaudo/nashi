// SPDX-License-Identifier: Apache-2.0
// Adding zero to no demand.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_plus_int_zeros(_ r: Recorder) {
    let lhs: Subscribers.Demand = .none
    let rhs: Int = 0
    let result = lhs + rhs
    r.record("max", result.max)
    r.record("isUnlimited", result == Subscribers.Demand.unlimited)
}
