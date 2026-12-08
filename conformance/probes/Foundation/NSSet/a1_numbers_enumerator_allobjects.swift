// SPDX-License-Identifier: Apache-2.0
// A1: whether the order of allObjects equals that of objectEnumerator().allObjects, for the numbers set.
import Foundation
import ProbeKit

/// An NSSet made with init(array:) from NSNumber members.
private func nset(_ a: [Int]) -> NSSet { NSSet(array: a.map { NSNumber(value: $0) }) }

/// The text of each member, in order.
private func key(_ a: [Any]) -> [String] { a.map { ($0 as? NSNumber)?.stringValue ?? ($0 as? String) ?? "?" } }

func probe_Foundation_NSSet_a1_numbers_enumerator_allobjects(_ r: Recorder) {
    let s = nset([1, 2, 3, 4, 5, 6, 7, 8])
    let all = key(s.allObjects)
    let o: [Any] = s.objectEnumerator().allObjects
    r.record("agree", key(o) == all)
}
