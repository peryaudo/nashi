// SPDX-License-Identifier: Apache-2.0
// M11: replaceObject(at: 1, with:) an equal NSMutableString: which object the set holds.
import Foundation
import ProbeKit

private func ms(_ s: String) -> NSMutableString { NSMutableString(string: s) }

/// Whether two objects are the same object.
private func same(_ a: Any?, _ b: AnyObject) -> Bool { (a as AnyObject?) === b }

func probe_Foundation_NSOrderedSet_m11_replace_with_equal_mutable_string(_ r: Recorder) {
    let held = ms("b"), other = ms("b")
    let m = NSMutableOrderedSet()
    m.add("a"); m.add(held); m.add("c")
    m.replaceObject(at: 1, with: other)
    r.record("count", m.count)
    r.record("is_held", same(m.object(at: 1), held))
    r.record("is_other", same(m.object(at: 1), other))
}
