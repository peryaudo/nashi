// SPDX-License-Identifier: Apache-2.0
// The compound assignments one after another.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_chain_assignments(_ r: Recorder) {
    var demand: Subscribers.Demand = .max(1)
    demand += 4
    demand *= 3
    demand -= Subscribers.Demand.max(5)
    demand += Subscribers.Demand.max(2)
    demand -= 1
    r.record("max", demand.max)
    r.record("isUnlimited", demand == Subscribers.Demand.unlimited)
}
