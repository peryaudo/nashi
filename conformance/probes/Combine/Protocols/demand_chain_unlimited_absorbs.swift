// SPDX-License-Identifier: Apache-2.0
// Operators applied after the demand became unlimited.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_chain_unlimited_absorbs(_ r: Recorder) {
    var demand: Subscribers.Demand = .max(3)
    demand += Subscribers.Demand.unlimited
    demand -= 100
    demand *= 0
    demand -= Subscribers.Demand.max(7)
    r.record("max", demand.max)
    r.record("isUnlimited", demand == Subscribers.Demand.unlimited)
}
