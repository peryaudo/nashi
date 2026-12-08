// SPDX-License-Identifier: Apache-2.0
// C9: NSMutableOrderedSet(capacity: 10): count, then three adds.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_c9_capacity_10(_ r: Recorder) {
    let m = NSMutableOrderedSet(capacity: 10)
    r.record("count", m.count)
    m.add("a"); m.add("b"); m.add("c")
    r.record("count_after_adds", m.count)
}
