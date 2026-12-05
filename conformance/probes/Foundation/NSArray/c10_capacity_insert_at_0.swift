// SPDX-License-Identifier: Apache-2.0
// C10: insert(_:at: 0) on a fresh NSMutableArray(capacity: 10): the count.
import Foundation
import ProbeKit

/// A string element as a Swift string, or nil when it is not one.
private func text(_ x: Any?) -> String? { x as? String }

func probe_Foundation_NSArray_c10_capacity_insert_at_0(_ r: Recorder) {
    let m = NSMutableArray(capacity: 10)
    m.insert("a", at: 0)
    r.record("count", m.count)
    r.record("first", text(m.firstObject))
}
