// SPDX-License-Identifier: Apache-2.0
// A demand in a string interpolation uses its description.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_description_interpolation(_ r: Recorder) {
    let finite = Subscribers.Demand.max(2)
    let unlimited = Subscribers.Demand.unlimited
    r.record("text", "\(finite) then \(unlimited)")
    r.record("matchesDescription", "\(finite)" == finite.description)
}
