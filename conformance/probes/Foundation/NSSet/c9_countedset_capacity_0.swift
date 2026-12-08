// SPDX-License-Identifier: Apache-2.0
// C9: NSCountedSet(capacity: 0): count.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_c9_countedset_capacity_0(_ r: Recorder) {
    let s = NSCountedSet(capacity: 0)
    r.record("count", s.count)
}
