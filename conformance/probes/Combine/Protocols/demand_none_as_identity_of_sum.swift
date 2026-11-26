// SPDX-License-Identifier: Apache-2.0
// The none demand as the starting value of a sum.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_none_as_identity_of_sum(_ r: Recorder) {
    let demands: [Subscribers.Demand] = [.max(1), .max(2), .max(3)]
    let total = demands.reduce(Subscribers.Demand.none, +)
    r.record("max", total.max)
    r.record("isUnlimited", total == Subscribers.Demand.unlimited)
}
