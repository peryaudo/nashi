// SPDX-License-Identifier: Apache-2.0
// >= between a demand and a demand, at zero and at the largest count.
// The public set observes the same behavior with other inputs in demand_greater_or_equal_demand_zero.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_greater_or_equal_demand_zero_other(_ r: Recorder) {
    let lhs0: Subscribers.Demand = .max(0)
    let rhs0: Subscribers.Demand = .none
    r.record("noneAndZero", lhs0 >= rhs0)
    let lhs1: Subscribers.Demand = .max(0)
    let rhs1: Subscribers.Demand = .max(2)
    r.record("noneAndOne", lhs1 >= rhs1)
    let lhs2: Subscribers.Demand = .max(Int.max - 1)
    let rhs2: Subscribers.Demand = .unlimited
    r.record("intMaxAndUnlimited", lhs2 >= rhs2)
}
