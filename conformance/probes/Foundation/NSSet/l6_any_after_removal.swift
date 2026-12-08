// SPDX-License-Identifier: Apache-2.0
// L6: anyObject() after that object is removed from a mutable set: whether the next answer is another member.
import Foundation
import ProbeKit

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

/// Whether two values are one object.
private func same(_ a: Any?, _ b: Any?) -> Bool {
    guard let a, let b else { return false }
    return (a as AnyObject) === (b as AnyObject)
}

func probe_Foundation_NSSet_l6_any_after_removal(_ r: Recorder) {
    let m = NSMutableSet()
    for i in 1...8 { m.add(num(i)) }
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
