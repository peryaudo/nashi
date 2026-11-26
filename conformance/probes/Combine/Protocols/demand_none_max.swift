// SPDX-License-Identifier: Apache-2.0
// The none demand has a max of zero.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_none_max(_ r: Recorder) {
    let demand = Subscribers.Demand.none
    r.record("max", demand.max)
}
