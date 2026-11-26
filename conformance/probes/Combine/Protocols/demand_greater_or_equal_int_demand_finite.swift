// SPDX-License-Identifier: Apache-2.0
// >= between an integer and a demand, finite counts.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_greater_or_equal_int_demand_finite(_ r: Recorder) {
    let lhs0: Int = 2
    let rhs0: Subscribers.Demand = .max(3)
    r.record("smaller", lhs0 >= rhs0)
    let lhs1: Int = 3
    let rhs1: Subscribers.Demand = .max(3)
    r.record("same", lhs1 >= rhs1)
    let lhs2: Int = 4
    let rhs2: Subscribers.Demand = .max(3)
    r.record("larger", lhs2 >= rhs2)
}
