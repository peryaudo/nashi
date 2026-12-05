// SPDX-License-Identifier: Apache-2.0
// M1: add(_:) on an empty array: count and lastObject.
import Foundation
import ProbeKit

/// A string element as a Swift string, or nil when it is not one.
private func text(_ x: Any?) -> String? { x as? String }

func probe_Foundation_NSArray_m1_add_to_empty(_ r: Recorder) {
    let m = NSMutableArray()
    m.add("a")
    r.record("count", m.count)
    r.record("last", text(m.lastObject))
}
