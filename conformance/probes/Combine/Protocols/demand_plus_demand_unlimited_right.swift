// SPDX-License-Identifier: Apache-2.0
// A finite demand plus unlimited is unlimited.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_plus_demand_unlimited_right(_ r: Recorder) {
    let lhs: Subscribers.Demand = .max(1)
    let rhs: Subscribers.Demand = .unlimited
    let result = lhs + rhs
    r.record("max", result.max)
    r.record("isUnlimited", result == Subscribers.Demand.unlimited)
}
