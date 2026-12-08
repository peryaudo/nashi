// SPDX-License-Identifier: Apache-2.0
// C6: NSSet(set:) from an NSMutableSet of one, then the source loses it: the count of the new set.
import Foundation
import ProbeKit

/// An NSMutableSet made with init() to which NSString members are added one by one.
private func mset(_ a: [String]) -> NSMutableSet {
    let m = NSMutableSet()
    for s in a { m.add(NSString(string: s)) }
    return m
}

func probe_Foundation_NSSet_c6_set_nsmutableset_independent_other(_ r: Recorder) {
    let src = mset(["k"])
    let s = NSSet(set: src)
    src.removeAllObjects()
    r.record("count", s.count)
}
