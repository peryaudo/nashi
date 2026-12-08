// SPDX-License-Identifier: Apache-2.0
// E1: enumerateObjects(_:) on the numbers 20 to 23: calls and members.
import Foundation
import ProbeKit

/// The members that are numbers, as integers, sorted.
private func ints(_ a: [Any]) -> [Int] { a.compactMap { ($0 as? NSNumber)?.intValue }.sorted() }

/// An NSSet made with init(array:) from NSNumber members.
private func nset(_ a: [Int]) -> NSSet { NSSet(array: a.map { NSNumber(value: $0) }) }

func probe_Foundation_NSSet_e1_enumerate_five_other(_ r: Recorder) {
    let s = nset([20, 21, 22, 23])
    var seen: [Any] = []
    s.enumerateObjects { x, _ in seen.append(x) }
    r.record("calls", seen.count)
    r.record("members", ints(seen))
}
