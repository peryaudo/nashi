// SPDX-License-Identifier: Apache-2.0
// T1: description of an NSMutableOrderedSet (two).
import Foundation
import ProbeKit

/// A mutable ordered set of strings filled with add(_:).
private func mset(_ a: [String]) -> NSMutableOrderedSet {
    let m = NSMutableOrderedSet()
    for x in a { m.add(x) }
    return m
}

func probe_Foundation_NSOrderedSet_t1_description_mutable_two(_ r: Recorder) {
    let s = mset(["a", "b"])
    let d = s.description
    r.record("text", d)
    r.record("utf16", d.utf16.map { Int($0) })
}
