// SPDX-License-Identifier: Apache-2.0
// >= between a demand and a demand, at zero and at the largest count.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_greater_or_equal_demand_zero(_ r: Recorder) {
    let lhs0: Subscribers.Demand = .none
    let rhs0: Subscribers.Demand = .max(0)
    r.record("noneAndZero", lhs0 >= rhs0)
    let lhs1: Subscribers.Demand = .none
    let rhs1: Subscribers.Demand = .max(1)
    r.record("noneAndOne", lhs1 >= rhs1)
    let lhs2: Subscribers.Demand = .max(Int.max)
    let rhs2: Subscribers.Demand = .unlimited
    r.record("intMaxAndUnlimited", lhs2 >= rhs2)
}
