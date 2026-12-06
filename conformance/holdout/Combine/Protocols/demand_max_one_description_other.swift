// SPDX-License-Identifier: Apache-2.0
// Ended the process: demand_max_negative_one_other (max(-7)) ended the oracle host's process in every run and was removed; this probe gives max(_:) a count that is not negative instead.
// The public set observes the same behavior with other inputs in demand_max_zero_description.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_max_one_description_other(_ r: Recorder) {
    let count: Int = 1
    let demand = Subscribers.Demand.max(count)
    r.record("max", demand.max)
    r.record("isUnlimited", demand == Subscribers.Demand.unlimited)
    r.record("description", demand.description)
}
