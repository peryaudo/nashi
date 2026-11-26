// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: subtracting a negative integer.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_minus_int_negative(_ r: Recorder) {
    let lhs: Subscribers.Demand = .max(5)
    let rhs: Int = -2
    let result = lhs - rhs
    r.record("max", result.max)
    r.record("isUnlimited", result == Subscribers.Demand.unlimited)
}
