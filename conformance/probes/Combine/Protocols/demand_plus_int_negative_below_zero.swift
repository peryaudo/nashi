// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: adding a negative integer larger than the demand.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_plus_int_negative_below_zero(_ r: Recorder) {
    let lhs: Subscribers.Demand = .max(1)
    let rhs: Int = -3
    let result = lhs + rhs
    r.record("max", result.max)
    r.record("isUnlimited", result == Subscribers.Demand.unlimited)
}
