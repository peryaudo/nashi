// SPDX-License-Identifier: Apache-2.0
// L2: member(_:) answers the held object or the argument, with two equal NSMutableStrings of another text.
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

/// An NSMutableString of a Swift string.
private func mstr(_ s: String) -> NSMutableString { NSMutableString(string: s) }

/// Whether two values are one object.
private func same(_ a: Any?, _ b: Any?) -> Bool {
    guard let a, let b else { return false }
    return (a as AnyObject) === (b as AnyObject)
}

func probe_Foundation_NSSet_l2_member_identity_other(_ r: Recorder) {
    let held = mstr("kiwi")
    let arg = mstr("kiwi")
    let s = NSSet(array: [held, str("fig")])
    let m = s.member(arg)
    r.record("is_held", same(m, held))
    r.record("is_argument", same(m, arg))
}
