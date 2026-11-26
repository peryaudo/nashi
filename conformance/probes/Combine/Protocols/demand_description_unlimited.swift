// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: the text of the unlimited demand.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_description_unlimited(_ r: Recorder) {
    r.record("description", Subscribers.Demand.unlimited.description)
}
