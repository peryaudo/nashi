// SPDX-License-Identifier: Apache-2.0
// The text of a finite demand.
// The public set observes the same behavior with other inputs in demand_description_max.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_description_max_other(_ r: Recorder) {
    r.record("description", Subscribers.Demand.max(17).description)
}
