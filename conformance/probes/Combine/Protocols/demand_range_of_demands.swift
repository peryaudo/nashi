// SPDX-License-Identifier: Apache-2.0
// Demands as the bounds of a closed range.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_range_of_demands(_ r: Recorder) {
    let range: ClosedRange<Subscribers.Demand> = .max(2) ... .max(5)
    r.record("containsThree", range.contains(.max(3)))
    r.record("containsFive", range.contains(.max(5)))
    r.record("containsSix", range.contains(.max(6)))
    r.record("containsUnlimited", range.contains(.unlimited))
}
