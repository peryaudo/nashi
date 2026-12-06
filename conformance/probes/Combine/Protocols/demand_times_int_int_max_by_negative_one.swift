// SPDX-License-Identifier: Apache-2.0
// Unspecified (spec memo N5): the negative product -Int.max, which fits.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_times_int_int_max_by_negative_one(_ r: Recorder) {
    let lhs: Subscribers.Demand = .max(Int.max)
    let rhs: Int = -1
    let result = lhs * rhs
    r.record("max", result.max)
    r.record("isUnlimited", result == Subscribers.Demand.unlimited)
}
