// SPDX-License-Identifier: Apache-2.0
// A2: whether the orders of the numbers 1 to 8 from ascending and descending arrays are equal.
import Foundation
import ProbeKit

/// An NSSet made with init(array:) from NSNumber members.
private func nset(_ a: [Int]) -> NSSet { NSSet(array: a.map { NSNumber(value: $0) }) }

/// The text of each member, in order.
private func key(_ a: [Any]) -> [String] { a.map { ($0 as? NSNumber)?.stringValue ?? ($0 as? String) ?? "?" } }

func probe_Foundation_NSSet_a2_numbers_ascending_descending_same(_ r: Recorder) {
    let a = nset([1, 2, 3, 4, 5, 6, 7, 8])
    let d = nset([8, 7, 6, 5, 4, 3, 2, 1])
    r.record("same", key(a.allObjects) == key(d.allObjects))
}
