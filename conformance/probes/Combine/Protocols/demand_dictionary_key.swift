// SPDX-License-Identifier: Apache-2.0
// Demands as dictionary keys.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_dictionary_key(_ r: Recorder) {
    var table: [Subscribers.Demand: String] = [:]
    table[.max(1)] = "one"
    table[.unlimited] = "all"
    table[.none] = "nothing"
    table[.max(0)] = "zero"
    r.record("count", table.count)
    r.record("none", table[.none])
    r.record("unlimited", table[.unlimited])
    r.record("missing", table[.max(2)])
}
