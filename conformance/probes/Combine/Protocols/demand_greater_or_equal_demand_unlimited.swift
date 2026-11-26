// SPDX-License-Identifier: Apache-2.0
// >= between a demand and a demand, with the unlimited demand.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_greater_or_equal_demand_unlimited(_ r: Recorder) {
    let lhs0: Subscribers.Demand = .unlimited
    let rhs0: Subscribers.Demand = .max(3)
    r.record("unlimitedAndFinite", lhs0 >= rhs0)
    let lhs1: Subscribers.Demand = .max(3)
    let rhs1: Subscribers.Demand = .unlimited
    r.record("finiteAndUnlimited", lhs1 >= rhs1)
    let lhs2: Subscribers.Demand = .unlimited
    let rhs2: Subscribers.Demand = .unlimited
    r.record("bothUnlimited", lhs2 >= rhs2)
}
