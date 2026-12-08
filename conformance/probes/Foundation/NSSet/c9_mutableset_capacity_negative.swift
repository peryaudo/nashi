// SPDX-License-Identifier: Apache-2.0
// C9: NSMutableSet(capacity: -1), alone in its probe: the count, or the call ends the process.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_c9_mutableset_capacity_negative(_ r: Recorder) {
    r.record("before", true)
    let s = NSMutableSet(capacity: -1)
    r.record("count", s.count)
}
