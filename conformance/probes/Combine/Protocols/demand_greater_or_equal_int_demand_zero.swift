// SPDX-License-Identifier: Apache-2.0
// >= between an integer and a demand, at zero and at the largest count.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_greater_or_equal_int_demand_zero(_ r: Recorder) {
    let lhs0: Int = 0
    let rhs0: Subscribers.Demand = .none
    r.record("zeroAndNone", lhs0 >= rhs0)
    let lhs1: Int = 1
    let rhs1: Subscribers.Demand = .max(0)
    r.record("oneAndZero", lhs1 >= rhs1)
    let lhs2: Int = -1
    let rhs2: Subscribers.Demand = .max(0)
    r.record("minusOneAndZero", lhs2 >= rhs2)
}
