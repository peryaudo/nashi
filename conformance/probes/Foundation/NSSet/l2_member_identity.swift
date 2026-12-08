// SPDX-License-Identifier: Apache-2.0
// L2: which object member(_:) answers: the member held or the argument (two equal NSMutableStrings).
import Foundation
import ProbeKit

/// An NSMutableString of a Swift string.
private func mstr(_ s: String) -> NSMutableString { NSMutableString(string: s) }

/// Whether two values are one object.
private func same(_ a: Any?, _ b: Any?) -> Bool {
    guard let a, let b else { return false }
    return (a as AnyObject) === (b as AnyObject)
}

func probe_Foundation_NSSet_l2_member_identity(_ r: Recorder) {
    let held = mstr("a")
    let arg = mstr("a")
    let s = NSSet(array: [held])
    let m = s.member(arg)
    r.record("is_held", same(m, held))
    r.record("is_argument", same(m, arg))
}
