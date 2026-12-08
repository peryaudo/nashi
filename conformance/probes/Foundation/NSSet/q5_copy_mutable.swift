// SPDX-License-Identifier: Apache-2.0
// Q5: copy() of an NSMutableSet: identity, class, count after the original changes, member identity.
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

/// An NSMutableString of a Swift string.
private func mstr(_ s: String) -> NSMutableString { NSMutableString(string: s) }

/// Whether an object is an instance of the class or of a subclass of it.
private func kind(_ o: Any?, _ c: AnyClass) -> Bool { (o as? NSObject)?.isKind(of: c) ?? false }

/// Whether two values are one object.
private func same(_ a: Any?, _ b: Any?) -> Bool {
    guard let a, let b else { return false }
    return (a as AnyObject) === (b as AnyObject)
}

func probe_Foundation_NSSet_q5_copy_mutable(_ r: Recorder) {
    let member = mstr("a")
    let m = NSMutableSet()
    m.add(member)
    let c = m.copy()
    r.record("identical", (c as AnyObject) === m)
    r.record("is_nsmutableset", kind(c, NSMutableSet.self))
    m.add(str("b"))
    r.record("count_after", (c as? NSSet)?.count ?? -1)
    r.record("member_is_original", same((c as? NSSet)?.anyObject(), member))
}
