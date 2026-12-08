// SPDX-License-Identifier: Apache-2.0
// C9: NSMutableSet(capacity: 1000): count.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_c9_mutableset_capacity_1000(_ r: Recorder) {
    let s = NSMutableSet(capacity: 1000)
    r.record("count", s.count)
}
