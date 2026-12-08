// SPDX-License-Identifier: Apache-2.0
// C9: NSCountedSet(capacity: 1000): count.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_c9_countedset_capacity_1000(_ r: Recorder) {
    let s = NSCountedSet(capacity: 1000)
    r.record("count", s.count)
}
