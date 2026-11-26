// SPDX-License-Identifier: Apache-2.0
// Equal demands are one member of a set.
import Combine
import ProbeKit

func probe_Combine_Protocols_demand_hash_set(_ r: Recorder) {
    let set: Set<Subscribers.Demand> = [.max(1), .max(1), .none, .max(0), .unlimited, .unlimited]
    r.record("count", set.count)
    r.record("containsUnlimited", set.contains(.unlimited))
    r.record("containsTwo", set.contains(.max(2)))
}
