// SPDX-License-Identifier: Apache-2.0
// E1: enumerateObjects(_:) on the numbers 1 to 5: calls and members passed.
import Foundation
import ProbeKit

/// The members that are numbers, as integers, sorted.
private func ints(_ a: [Any]) -> [Int] { a.compactMap { ($0 as? NSNumber)?.intValue }.sorted() }

/// An NSSet made with init(array:) from NSNumber members.
private func nset(_ a: [Int]) -> NSSet { NSSet(array: a.map { NSNumber(value: $0) }) }

func probe_Foundation_NSSet_e1_enumerate_five(_ r: Recorder) {
    let s = nset([1, 2, 3, 4, 5])
    var seen: [Any] = []
    s.enumerateObjects { x, _ in seen.append(x) }
    r.record("calls", seen.count)
    r.record("members", ints(seen))
}
