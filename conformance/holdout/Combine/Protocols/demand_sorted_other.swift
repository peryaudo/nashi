// SPDX-License-Identifier: Apache-2.0
// Sorting demands puts the unlimited demand last.
// The public set observes the same behavior with other inputs in demand_sorted.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_sorted_other(_ r: Recorder) {
    let demands: [Subscribers.Demand] = [.max(50), .unlimited, .max(2), .max(49), .max(1)]
    r.record("sorted", demands.sorted().map { $0.max })
}
