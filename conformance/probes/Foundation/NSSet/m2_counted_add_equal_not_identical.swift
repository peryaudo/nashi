// SPDX-License-Identifier: Apache-2.0
// M2: add(_:) of two equal NSMutableStrings on a counted set: which object member answers and the counter.
import Foundation
import ProbeKit

/// An NSMutableString of a Swift string.
private func mstr(_ s: String) -> NSMutableString { NSMutableString(string: s) }

/// Whether two values are one object.
private func same(_ a: Any?, _ b: Any?) -> Bool {
    guard let a, let b else { return false }
    return (a as AnyObject) === (b as AnyObject)
}

func probe_Foundation_NSSet_m2_counted_add_equal_not_identical(_ r: Recorder) {
    let first = mstr("a")
    let second = mstr("a")
    let c = NSCountedSet(capacity: 0)
    c.add(first)
    c.add(second)
    r.record("holds_first", same(c.member(mstr("a")), first))
    r.record("holds_second", same(c.member(mstr("a")), second))
    r.record("count_for_a", c.count(for: "a"))
}
