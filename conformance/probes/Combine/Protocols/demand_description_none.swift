// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: the text of the none demand.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_description_none(_ r: Recorder) {
    r.record("description", Subscribers.Demand.none.description)
}
