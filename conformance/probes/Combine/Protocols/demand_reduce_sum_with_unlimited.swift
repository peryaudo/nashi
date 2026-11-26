// SPDX-License-Identifier: Apache-2.0
// A sum of demands that contains the unlimited demand.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_reduce_sum_with_unlimited(_ r: Recorder) {
    let demands: [Subscribers.Demand] = [.max(1), .unlimited, .max(3)]
    let total = demands.reduce(Subscribers.Demand.none, +)
    r.record("max", total.max)
    r.record("isUnlimited", total == Subscribers.Demand.unlimited)
}
