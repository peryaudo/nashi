// SPDX-License-Identifier: Apache-2.0
// A2: the Swift set read before add and remove: count and membership after both.
import Foundation
import ProbeKit

/// A mutable ordered set of strings filled with add(_:).
private func mset(_ a: [String]) -> NSMutableOrderedSet {
    let m = NSMutableOrderedSet()
    for x in a { m.add(x) }
    return m
}

func probe_Foundation_NSOrderedSet_a2_set_after_changes(_ r: Recorder) {
    let m = mset(["a", "b", "c"])
    let st = m.set
    m.add("d")
    m.removeObject(at: 0)
    r.record("count", st.count)
    r.record("hasAdded", st.contains("d"))
    r.record("hasRemoved", st.contains("a"))
}
