// SPDX-License-Identifier: Apache-2.0
// The unlimited demand found among others.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_unlimited_in_collection(_ r: Recorder) {
    let demands: [Subscribers.Demand] = [.max(1), .unlimited, .none, .unlimited]
    r.record("firstIndex", demands.firstIndex(of: .unlimited))
    r.record("count", demands.filter { $0 == Subscribers.Demand.unlimited }.count)
}
