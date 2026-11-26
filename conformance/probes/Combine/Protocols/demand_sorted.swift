// SPDX-License-Identifier: Apache-2.0
// Sorting demands puts the unlimited demand last.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_sorted(_ r: Recorder) {
    let demands: [Subscribers.Demand] = [.unlimited, .max(3), .none, .max(7)]
    r.record("sorted", demands.sorted().map { $0.max })
}
