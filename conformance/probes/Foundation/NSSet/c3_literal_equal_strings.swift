// SPDX-License-Identifier: Apache-2.0
// C3: the array literal with two equal NSMutableStrings: count and which of the two the set holds.
import Foundation
import ProbeKit

/// An NSMutableString of a Swift string.
private func mstr(_ s: String) -> NSMutableString { NSMutableString(string: s) }

/// Whether two values are one object.
private func same(_ a: Any?, _ b: Any?) -> Bool {
    guard let a, let b else { return false }
    return (a as AnyObject) === (b as AnyObject)
}

func probe_Foundation_NSSet_c3_literal_equal_strings(_ r: Recorder) {
    let first = mstr("a")
    let second = mstr("a")
    let s = { () -> NSSet in let x: NSSet = [first, second]; return x }()
    r.record("count", s.count)
    r.record("holds_first", same(s.anyObject(), first))
    r.record("holds_second", same(s.anyObject(), second))
}
