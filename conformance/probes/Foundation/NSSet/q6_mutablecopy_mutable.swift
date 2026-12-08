// SPDX-License-Identifier: Apache-2.0
// Q6: mutableCopy() of an NSMutableSet: identity, class, the original's count after the copy changes.
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

/// An NSMutableSet made with init() to which NSString members are added one by one.
private func mset(_ a: [String]) -> NSMutableSet {
    let m = NSMutableSet()
    for s in a { m.add(NSString(string: s)) }
    return m
}

/// Whether an object is an instance of the class or of a subclass of it.
private func kind(_ o: Any?, _ c: AnyClass) -> Bool { (o as? NSObject)?.isKind(of: c) ?? false }

func probe_Foundation_NSSet_q6_mutablecopy_mutable(_ r: Recorder) {
    let s = mset(["a", "b"])
    let c = s.mutableCopy()
    r.record("identical", (c as AnyObject) === s)
    r.record("is_nsmutableset", kind(c, NSMutableSet.self))
    (c as? NSMutableSet)?.add(str("z"))
    r.record("original_count", s.count)
    r.record("copy_count", (c as? NSSet)?.count ?? -1)
}
