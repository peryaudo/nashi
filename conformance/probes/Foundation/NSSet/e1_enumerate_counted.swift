// SPDX-License-Identifier: Apache-2.0
// E1: enumerateObjects(_:) on a counted set holding a three times and b once: calls.
import Foundation
import ProbeKit

/// The members that are strings, sorted.
private func strs(_ a: [Any]) -> [String] { a.compactMap { $0 as? String }.sorted() }

/// An NSCountedSet made with init(capacity: 0) to which NSString members are added one by one, repeats included.
private func cset(_ a: [String]) -> NSCountedSet {
    let c = NSCountedSet(capacity: 0)
    for s in a { c.add(NSString(string: s)) }
    return c
}

func probe_Foundation_NSSet_e1_enumerate_counted(_ r: Recorder) {
    let c = cset(["a", "a", "a", "b"])
    var seen: [Any] = []
    c.enumerateObjects { x, _ in seen.append(x) }
    r.record("calls", seen.count)
    r.record("members", strs(seen))
}
