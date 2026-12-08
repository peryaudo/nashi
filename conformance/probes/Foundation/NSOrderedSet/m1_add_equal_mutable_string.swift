// SPDX-License-Identifier: Apache-2.0
// M1: add of an NSMutableString equal to a member: which object is at index 1.
import Foundation
import ProbeKit

private func ms(_ s: String) -> NSMutableString { NSMutableString(string: s) }

/// Whether two objects are the same object.
private func same(_ a: Any?, _ b: AnyObject) -> Bool { (a as AnyObject?) === b }

func probe_Foundation_NSOrderedSet_m1_add_equal_mutable_string(_ r: Recorder) {
    let held = ms("b")
    let m = NSMutableOrderedSet()
    m.add("a"); m.add(held); m.add("c")
    let other = ms("b")
    m.add(other)
    r.record("count", m.count)
    r.record("is_held", same(m.object(at: 1), held))
    r.record("is_other", same(m.object(at: 1), other))
}
