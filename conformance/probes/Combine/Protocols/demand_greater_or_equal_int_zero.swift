// SPDX-License-Identifier: Apache-2.0
// >= between a demand and an integer, at zero and at the largest count.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_greater_or_equal_int_zero(_ r: Recorder) {
    let lhs0: Subscribers.Demand = .none
    let rhs0: Int = 0
    r.record("noneAndZero", lhs0 >= rhs0)
    let lhs1: Subscribers.Demand = .max(0)
    let rhs1: Int = 1
    r.record("zeroAndOne", lhs1 >= rhs1)
    let lhs2: Subscribers.Demand = .max(0)
    let rhs2: Int = -1
    r.record("zeroAndMinusOne", lhs2 >= rhs2)
}
