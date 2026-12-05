// SPDX-License-Identifier: Apache-2.0
// M6: removeAllObjects() on an empty array: count.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_m6_removeAll_empty(_ r: Recorder) {
    let m = NSMutableArray()
    m.removeAllObjects()
    r.record("count", m.count)
}
