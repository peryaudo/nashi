// SPDX-License-Identifier: Apache-2.0
// C9: NSMutableOrderedSet(capacity: 7): count, then four adds.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_c9_capacity_7_other(_ r: Recorder) {
    let m = NSMutableOrderedSet(capacity: 7)
    r.record("count", m.count)
    m.add("a"); m.add("b"); m.add("c"); m.add("d")
    r.record("count_after_adds", m.count)
}
