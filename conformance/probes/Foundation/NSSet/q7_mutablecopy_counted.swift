// SPDX-License-Identifier: Apache-2.0
// Q7: mutableCopy() of a counted set holding a three times: class, count, counter, and the counter after the original gets a once more.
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

func probe_Foundation_NSSet_q7_mutablecopy_counted(_ r: Recorder) {
    let src = cset(["a", "a", "a"])
    let c = src.mutableCopy()
    r.record("is_nscountedset", kind(c, NSCountedSet.self))
    r.record("is_nsmutableset", kind(c, NSMutableSet.self))
    r.record("count", (c as? NSSet)?.count ?? -1)
    r.record("count_for_a", (c as? NSCountedSet)?.count(for: "a"))
    src.add(str("a"))
    r.record("count_for_a_after", (c as? NSCountedSet)?.count(for: "a"))
}
