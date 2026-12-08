// SPDX-License-Identifier: Apache-2.0
// L7: count(for:) asked with an equal object that is not identical.
import Foundation
import ProbeKit

/// An NSMutableString of a Swift string.
private func mstr(_ s: String) -> NSMutableString { NSMutableString(string: s) }

func probe_Foundation_NSSet_l7_equal_not_identical(_ r: Recorder) {
    let c = NSCountedSet(capacity: 0)
    c.add(mstr("a"))
    c.add(mstr("a"))
    r.record("count_for_a", c.count(for: mstr("a")))
}
