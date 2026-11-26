// SPDX-License-Identifier: Apache-2.0
// >= between a demand and an integer, finite counts.
// The public set observes the same behavior with other inputs in demand_greater_or_equal_int_finite.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_greater_or_equal_int_finite_other(_ r: Recorder) {
    let lhs0: Subscribers.Demand = .max(10)
    let rhs0: Int = 25
    r.record("smaller", lhs0 >= rhs0)
    let lhs1: Subscribers.Demand = .max(25)
    let rhs1: Int = 25
    r.record("same", lhs1 >= rhs1)
    let lhs2: Subscribers.Demand = .max(40)
    let rhs2: Int = 25
    r.record("larger", lhs2 >= rhs2)
}
