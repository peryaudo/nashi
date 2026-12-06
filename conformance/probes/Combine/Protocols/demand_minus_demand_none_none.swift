// SPDX-License-Identifier: Apache-2.0
// Bounds the ended calls (spec memo B1): none minus none.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_minus_demand_none_none(_ r: Recorder) {
    let lhs: Subscribers.Demand = .none
    let rhs: Subscribers.Demand = .none
    let result = lhs - rhs
    r.record("max", result.max)
    r.record("isUnlimited", result == Subscribers.Demand.unlimited)
}
