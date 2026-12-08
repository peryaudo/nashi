// SPDX-License-Identifier: Apache-2.0
// A3: allObjects is taken at the call: the kept array's count after the set changes.
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

/// The members that are strings, sorted.
private func strs(_ a: [Any]) -> [String] { a.compactMap { $0 as? String }.sorted() }

/// An NSMutableSet made with init() to which NSString members are added one by one.
private func mset(_ a: [String]) -> NSMutableSet {
    let m = NSMutableSet()
    for s in a { m.add(NSString(string: s)) }
    return m
}

func probe_Foundation_NSSet_a3_allobjects_snapshot(_ r: Recorder) {
    let m = mset(["a", "b", "c"])
    let kept = m.allObjects
    m.add(str("d"))
    m.remove(str("a"))
    r.record("kept_count", kept.count)
    r.record("kept", strs(kept))
}
