// SPDX-License-Identifier: Apache-2.0
// M3: remove(_:) with an equal object that is not identical: count and contains.
import Foundation
import ProbeKit

/// An NSMutableString of a Swift string.
private func mstr(_ s: String) -> NSMutableString { NSMutableString(string: s) }

func probe_Foundation_NSSet_m3_remove_equal_not_identical(_ r: Recorder) {
    let m = NSMutableSet()
    m.add(mstr("a"))
    m.remove(mstr("a"))
    r.record("count", m.count)
}
