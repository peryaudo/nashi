// SPDX-License-Identifier: Apache-2.0
// The max of the unlimited demand is nil.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_unlimited_max_is_nil(_ r: Recorder) {
    let demand = Subscribers.Demand.unlimited
    r.record("max", demand.max)
    r.record("isNil", demand.max == nil)
}
