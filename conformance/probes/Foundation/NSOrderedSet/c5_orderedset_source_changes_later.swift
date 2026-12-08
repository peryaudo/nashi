// SPDX-License-Identifier: Apache-2.0
// C5: init(orderedSet:) of a mutable source that then gains a member.
import Foundation
import ProbeKit

/// A mutable ordered set of strings filled with add(_:).
private func mset(_ a: [String]) -> NSMutableOrderedSet {
    let m = NSMutableOrderedSet()
    for x in a { m.add(x) }
    return m
}

func probe_Foundation_NSOrderedSet_c5_orderedset_source_changes_later(_ r: Recorder) {
    let src = mset(["a", "b"])
    let s = NSOrderedSet(orderedSet: src)
    src.add("c")
    r.record("count", s.count)
}
