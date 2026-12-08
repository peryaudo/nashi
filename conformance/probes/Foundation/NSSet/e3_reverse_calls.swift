// SPDX-License-Identifier: Apache-2.0
// E3: enumerateObjects(options: .reverse) on the numbers 1 to 8: calls, members, and whether the order is the reverse of enumerateObjects(_:), the same, or neither.
import Foundation
import ProbeKit

/// The members that are numbers, as integers, sorted.
private func ints(_ a: [Any]) -> [Int] { a.compactMap { ($0 as? NSNumber)?.intValue }.sorted() }

/// An NSSet made with init(array:) from NSNumber members.
private func nset(_ a: [Int]) -> NSSet { NSSet(array: a.map { NSNumber(value: $0) }) }

/// The text of each member, in order.
private func key(_ a: [Any]) -> [String] { a.map { ($0 as? NSNumber)?.stringValue ?? ($0 as? String) ?? "?" } }

func probe_Foundation_NSSet_e3_reverse_calls(_ r: Recorder) {
    let s = nset([1, 2, 3, 4, 5, 6, 7, 8])
    var plain: [Any] = []
    s.enumerateObjects { x, _ in plain.append(x) }
    var rev: [Any] = []
    s.enumerateObjects(options: .reverse, using: { x, _ in rev.append(x) })
    r.record("calls", rev.count)
    r.record("members", ints(rev))
    r.record("is_reverse", key(rev) == key(plain).reversed())
    r.record("is_same", key(rev) == key(plain))
}
