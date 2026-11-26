// SPDX-License-Identifier: Apache-2.0
// The max property after arithmetic on the demand.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_max_property_after_arithmetic(_ r: Recorder) {
    var demand = Subscribers.Demand.max(4)
    demand += 6
    demand -= 3
    r.record("max", demand.max)
}
