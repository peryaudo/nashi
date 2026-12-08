// SPDX-License-Identifier: Apache-2.0
// K10: whether m.union(_:) builds with a set literal; the count after.
import Foundation
import ProbeKit

/// The members that are strings, sorted.
private func strs(_ a: [Any]) -> [String] { a.compactMap { $0 as? String }.sorted() }

/// An NSMutableSet made with init() to which NSString members are added one by one.
private func mset(_ a: [String]) -> NSMutableSet {
    let m = NSMutableSet()
    for s in a { m.add(NSString(string: s)) }
    return m
}

func probe_Foundation_NSSet_k10_union_literal(_ r: Recorder) {
    let m = mset(["a", "c"])
    m.union(["a", "b"])
    r.record("count", m.count)
    r.record("members", strs(m.allObjects))
}
