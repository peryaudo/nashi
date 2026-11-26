// SPDX-License-Identifier: Apache-2.0
// Several operators in one expression.
// The public set observes the same behavior with other inputs in demand_chain_add_multiply_subtract.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_chain_other(_ r: Recorder) {
    let four: Subscribers.Demand = .max(4)
    let six: Subscribers.Demand = .max(6)
    let result = (four + six) * 3 - 5
    r.record("max", result.max)
    r.record("isUnlimited", result == Subscribers.Demand.unlimited)
}
