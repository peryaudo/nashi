// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: the text of a finite demand.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_description_max(_ r: Recorder) {
    r.record("description", Subscribers.Demand.max(3).description)
}
