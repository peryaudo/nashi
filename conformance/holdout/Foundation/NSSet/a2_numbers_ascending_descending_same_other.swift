// SPDX-License-Identifier: Apache-2.0
// A2: whether the orders of the numbers 11 to 18 from ascending and descending arrays are equal.
import Foundation
import ProbeKit

/// An NSSet made with init(array:) from NSNumber members.
private func nset(_ a: [Int]) -> NSSet { NSSet(array: a.map { NSNumber(value: $0) }) }

/// The text of each member, in order.
private func key(_ a: [Any]) -> [String] { a.map { ($0 as? NSNumber)?.stringValue ?? ($0 as? String) ?? "?" } }

func probe_Foundation_NSSet_a2_numbers_ascending_descending_same_other(_ r: Recorder) {
    let a = nset([11, 12, 13, 14, 15, 16, 17, 18])
    let d = nset([18, 17, 16, 15, 14, 13, 12, 11])
    r.record("same", key(a.allObjects) == key(d.allObjects))
}
