// SPDX-License-Identifier: Apache-2.0
// >= between an integer and a demand, with the unlimited demand.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_greater_or_equal_int_demand_unlimited(_ r: Recorder) {
    let lhs0: Int = 3
    let rhs0: Subscribers.Demand = .unlimited
    r.record("smallAndUnlimited", lhs0 >= rhs0)
    let lhs1: Int = Int.max
    let rhs1: Subscribers.Demand = .unlimited
    r.record("intMaxAndUnlimited", lhs1 >= rhs1)
}
