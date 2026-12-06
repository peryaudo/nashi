// SPDX-License-Identifier: Apache-2.0
// Bounds the ended calls (spec memo B1): a demand minus an equal demand leaves zero.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_minus_demand_equal_two(_ r: Recorder) {
    let lhs: Subscribers.Demand = .max(2)
    let rhs: Subscribers.Demand = .max(2)
    let result = lhs - rhs
    r.record("max", result.max)
    r.record("isUnlimited", result == Subscribers.Demand.unlimited)
}
