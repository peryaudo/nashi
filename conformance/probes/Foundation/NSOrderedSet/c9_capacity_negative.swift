// SPDX-License-Identifier: Apache-2.0
// C9: NSMutableOrderedSet(capacity: -1) (may end the process).
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_c9_capacity_negative(_ r: Recorder) {
    let m = NSMutableOrderedSet(capacity: -1)
    r.record("count", m.count)
}
