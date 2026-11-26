// SPDX-License-Identifier: Apache-2.0
// >= between a demand and a demand as the predicate of a filter.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_greater_or_equal_demand_filter(_ r: Recorder) {
    let demands: [Subscribers.Demand] = [.none, .max(1), .max(3), .max(5), .unlimited]
    let pivot: Subscribers.Demand = .max(3)
    let kept = demands.filter { $0 >= pivot }
    r.record("kept", kept.map { $0.max })
    r.record("count", kept.count)
}
