// SPDX-License-Identifier: Apache-2.0
// M6: addObjects(from: [y, y, x, z]) to {x}: count and members.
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

func probe_Foundation_NSSet_m6_addobjects_repeats_other(_ r: Recorder) {
    let m = mset(["x"])
    m.addObjects(from: ["y", "y", "x", "z"].map { str($0) })
    r.record("count", m.count)
    r.record("members", strs(m.allObjects))
}
