// SPDX-License-Identifier: Apache-2.0
// K10: m.minus(_:) with a set literal of two: the count after.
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

func probe_Foundation_NSSet_k10_minus_literal_other(_ r: Recorder) {
    let m = mset(["p", "q", "r"])
    m.minus(["p", "r"])
    r.record("count", m.count)
    r.record("members", strs(m.allObjects))
}
