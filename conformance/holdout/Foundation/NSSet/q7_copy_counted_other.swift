// SPDX-License-Identifier: Apache-2.0
// Q7: copy() of a counted set holding b twice: class, count, counter, and the counter after the original gets b once more.
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

/// An NSCountedSet made with init(capacity: 0) to which NSString members are added one by one, repeats included.
private func cset(_ a: [String]) -> NSCountedSet {
    let c = NSCountedSet(capacity: 0)
    for s in a { c.add(NSString(string: s)) }
    return c
}

/// Whether an object is an instance of the class or of a subclass of it.
private func kind(_ o: Any?, _ c: AnyClass) -> Bool { (o as? NSObject)?.isKind(of: c) ?? false }

func probe_Foundation_NSSet_q7_copy_counted_other(_ r: Recorder) {
    let src = cset(["b", "b"])
    let c = src.copy()
    r.record("is_nscountedset", kind(c, NSCountedSet.self))
    r.record("is_nsmutableset", kind(c, NSMutableSet.self))
    r.record("count", (c as? NSSet)?.count ?? -1)
    r.record("count_for_b", (c as? NSCountedSet)?.count(for: "b"))
    src.add(str("b"))
    r.record("count_for_b_after", (c as? NSCountedSet)?.count(for: "b"))
}
