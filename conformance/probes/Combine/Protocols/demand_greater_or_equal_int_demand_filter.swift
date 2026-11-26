// SPDX-License-Identifier: Apache-2.0
// >= between an integer and a demand as the predicate of a filter.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_greater_or_equal_int_demand_filter(_ r: Recorder) {
    let counts: [Int] = [0, 1, 3, 5, Int.max]
    let pivot: Subscribers.Demand = .max(3)
    let unlimited: Subscribers.Demand = .unlimited
    r.record("againstFinite", counts.filter { $0 >= pivot })
    r.record("againstUnlimited", counts.filter { $0 >= unlimited })
}
