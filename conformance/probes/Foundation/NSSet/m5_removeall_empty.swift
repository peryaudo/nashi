// SPDX-License-Identifier: Apache-2.0
// M5: removeAllObjects() on an empty set: count.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_m5_removeall_empty(_ r: Recorder) {
    let m = NSMutableSet()
    m.removeAllObjects()
    r.record("count", m.count)
}
