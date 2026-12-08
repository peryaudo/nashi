// SPDX-License-Identifier: Apache-2.0
// C6: NSSet(set:) from an NSMutableSet, then the source gets another member: the count of the new set.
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

func probe_Foundation_NSSet_c6_set_nsmutableset_independent(_ r: Recorder) {
    let src = mset(["a", "b"])
    let s = NSSet(set: src)
    src.add(str("c"))
    r.record("count", s.count)
}
