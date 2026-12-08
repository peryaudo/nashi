// SPDX-License-Identifier: Apache-2.0
// Q6: mutableCopy() of an NSSet: identity, class, the original's count after the copy changes.
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

/// An NSSet made with init(array:) from NSString members.
private func sset(_ a: [String]) -> NSSet { NSSet(array: a.map { NSString(string: $0) }) }

/// Whether an object is an instance of the class or of a subclass of it.
private func kind(_ o: Any?, _ c: AnyClass) -> Bool { (o as? NSObject)?.isKind(of: c) ?? false }

func probe_Foundation_NSSet_q6_mutablecopy_immutable(_ r: Recorder) {
    let s = sset(["a", "b"])
    let c = s.mutableCopy()
    r.record("identical", (c as AnyObject) === s)
    r.record("is_nsmutableset", kind(c, NSMutableSet.self))
    (c as? NSMutableSet)?.add(str("z"))
    r.record("original_count", s.count)
    r.record("copy_count", (c as? NSSet)?.count ?? -1)
}
