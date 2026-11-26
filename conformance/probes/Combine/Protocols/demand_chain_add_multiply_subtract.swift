// SPDX-License-Identifier: Apache-2.0
// Several operators in one expression.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_chain_add_multiply_subtract(_ r: Recorder) {
    let two: Subscribers.Demand = .max(2)
    let three: Subscribers.Demand = .max(3)
    let result = (two + three) * 2 - 1
    r.record("max", result.max)
    r.record("isUnlimited", result == Subscribers.Demand.unlimited)
}
