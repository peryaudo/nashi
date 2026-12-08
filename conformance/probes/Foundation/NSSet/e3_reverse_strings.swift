// SPDX-License-Identifier: Apache-2.0
// E3: enumerateObjects(options: .reverse) on the strings a to h: whether the order is the reverse of enumerateObjects(_:), the same, or neither.
import Foundation
import ProbeKit

/// An NSSet made with init(array:) from NSString members.
private func sset(_ a: [String]) -> NSSet { NSSet(array: a.map { NSString(string: $0) }) }

/// The text of each member, in order.
private func key(_ a: [Any]) -> [String] { a.map { ($0 as? NSNumber)?.stringValue ?? ($0 as? String) ?? "?" } }

func probe_Foundation_NSSet_e3_reverse_strings(_ r: Recorder) {
    let s = sset(["a", "b", "c", "d", "e", "f", "g", "h"])
    var plain: [Any] = []
    s.enumerateObjects { x, _ in plain.append(x) }
    var rev: [Any] = []
    s.enumerateObjects(options: .reverse, using: { x, _ in rev.append(x) })
    r.record("calls", rev.count)
    r.record("is_reverse", key(rev) == key(plain).reversed())
    r.record("is_same", key(rev) == key(plain))
}
