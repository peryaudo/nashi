// SPDX-License-Identifier: Apache-2.0
// max(0) is a demand for nothing.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_max_zero(_ r: Recorder) {
    let demand = Subscribers.Demand.max(0)
    r.record("max", demand.max)
    r.record("equalsNone", demand == Subscribers.Demand.none)
}
