// SPDX-License-Identifier: Apache-2.0
// L6: anyObject() after that object is removed from a mutable set of the strings a to e.
import Foundation
import ProbeKit

/// An NSMutableSet made with init() to which NSString members are added one by one.
private func mset(_ a: [String]) -> NSMutableSet {
    let m = NSMutableSet()
    for s in a { m.add(NSString(string: s)) }
    return m
}

/// Whether two values are one object.
private func same(_ a: Any?, _ b: Any?) -> Bool {
    guard let a, let b else { return false }
    return (a as AnyObject) === (b as AnyObject)
}

func probe_Foundation_NSSet_l6_any_after_removal_other(_ r: Recorder) {
    let m = mset(["a", "b", "c", "d", "e"])
    guard let a = m.anyObject() else {
        r.record("had_any", false)
        return
    }
    r.record("had_any", true)
    m.remove(a)
    let b = m.anyObject()
    r.record("next_is_nil", b == nil)
    r.record("next_is_member", b.map { m.contains($0) } ?? false)
    r.record("next_is_removed", same(a, b))
}
