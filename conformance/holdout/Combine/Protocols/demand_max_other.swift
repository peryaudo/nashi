// SPDX-License-Identifier: Apache-2.0
// max(_:) creates a demand whose max is the given count.
// The public set observes the same behavior with other inputs in demand_max_basic.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_max_other(_ r: Recorder) {
    let demand = Subscribers.Demand.max(42)
    r.record("max", demand.max)
}
