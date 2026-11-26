// SPDX-License-Identifier: Apache-2.0
// A sum of demands that starts from none.
// The public set observes the same behavior with other inputs in demand_none_as_identity_of_sum.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_reduce_sum_other(_ r: Recorder) {
    let demands: [Subscribers.Demand] = [.max(10), .max(20), .max(30), .max(40)]
    let total = demands.reduce(Subscribers.Demand.none, +)
    r.record("max", total.max)
    r.record("isUnlimited", total == Subscribers.Demand.unlimited)
}
