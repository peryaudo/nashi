// SPDX-License-Identifier: Apache-2.0
// A2: allObjects of the NSNumbers 1 to 8 made from the array in ascending order, as it comes.
import Foundation
import ProbeKit

/// An NSSet made with init(array:) from NSNumber members.
private func nset(_ a: [Int]) -> NSSet { NSSet(array: a.map { NSNumber(value: $0) }) }

/// The text of each member, in order.
private func key(_ a: [Any]) -> [String] { a.map { ($0 as? NSNumber)?.stringValue ?? ($0 as? String) ?? "?" } }

func probe_Foundation_NSSet_a2_numbers_ascending_order(_ r: Recorder) {
    let s = nset([1, 2, 3, 4, 5, 6, 7, 8])
    r.record("order", key(s.allObjects))
}
