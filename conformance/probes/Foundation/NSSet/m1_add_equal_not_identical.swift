// SPDX-License-Identifier: Apache-2.0
// M1: add(_:) of two equal NSMutableStrings: count and which the set holds afterwards.
import Foundation
import ProbeKit

/// An NSMutableString of a Swift string.
private func mstr(_ s: String) -> NSMutableString { NSMutableString(string: s) }

/// Whether two values are one object.
private func same(_ a: Any?, _ b: Any?) -> Bool {
    guard let a, let b else { return false }
    return (a as AnyObject) === (b as AnyObject)
}

func probe_Foundation_NSSet_m1_add_equal_not_identical(_ r: Recorder) {
    let first = mstr("a")
    let second = mstr("a")
    let m = NSMutableSet()
    m.add(first)
    m.add(second)
    r.record("count", m.count)
    r.record("holds_first", same(m.member(mstr("a")), first))
    r.record("holds_second", same(m.member(mstr("a")), second))
}
