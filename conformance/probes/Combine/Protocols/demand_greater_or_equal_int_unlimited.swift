// SPDX-License-Identifier: Apache-2.0
// >= between a demand and an integer, with the unlimited demand.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_greater_or_equal_int_unlimited(_ r: Recorder) {
    let lhs0: Subscribers.Demand = .unlimited
    let rhs0: Int = 3
    r.record("unlimitedAndSmall", lhs0 >= rhs0)
    let lhs1: Subscribers.Demand = .unlimited
    let rhs1: Int = Int.max
    r.record("unlimitedAndIntMax", lhs1 >= rhs1)
}
