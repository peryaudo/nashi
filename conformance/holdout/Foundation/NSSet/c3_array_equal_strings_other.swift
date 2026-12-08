// SPDX-License-Identifier: Apache-2.0
// C3: init(array:) with two equal NSMutableStrings of another text: count and which the set holds.
import Foundation
import ProbeKit

/// An NSMutableString of a Swift string.
private func mstr(_ s: String) -> NSMutableString { NSMutableString(string: s) }

/// Whether two values are one object.
private func same(_ a: Any?, _ b: Any?) -> Bool {
    guard let a, let b else { return false }
    return (a as AnyObject) === (b as AnyObject)
}

func probe_Foundation_NSSet_c3_array_equal_strings_other(_ r: Recorder) {
    let first = mstr("hello")
    let second = mstr("hello")
    let s = NSSet(array: [first, second])
    r.record("count", s.count)
    r.record("holds_first", same(s.anyObject(), first))
    r.record("holds_second", same(s.anyObject(), second))
}
