// SPDX-License-Identifier: Apache-2.0
// The smallest and the largest of several demands.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_min_max(_ r: Recorder) {
    let demands: [Subscribers.Demand] = [.max(4), .unlimited, .max(1)]
    r.record("min", demands.min().map { $0.max })
    r.record("maxIsUnlimited", demands.max() == Subscribers.Demand.unlimited)
    r.record("pairMax", Swift.max(Subscribers.Demand.max(2), Subscribers.Demand.max(9)).max)
    r.record("pairMin", Swift.min(Subscribers.Demand.max(2), Subscribers.Demand.max(9)).max)
}
