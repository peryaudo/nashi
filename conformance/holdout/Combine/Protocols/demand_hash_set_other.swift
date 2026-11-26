// SPDX-License-Identifier: Apache-2.0
// Equal demands are one member of a set.
// The public set observes the same behavior with other inputs in demand_hash_set.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_hash_set_other(_ r: Recorder) {
    let set: Set<Subscribers.Demand> = [.max(8), .max(4), .max(8), .max(4), .max(4), .unlimited]
    r.record("count", set.count)
    r.record("containsUnlimited", set.contains(.unlimited))
    r.record("containsTwo", set.contains(.max(2)))
}
