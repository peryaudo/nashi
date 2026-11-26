// SPDX-License-Identifier: Apache-2.0
// max(_:) creates a demand whose max is the given count.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_max_basic(_ r: Recorder) {
    let demand = Subscribers.Demand.max(3)
    r.record("max", demand.max)
}
