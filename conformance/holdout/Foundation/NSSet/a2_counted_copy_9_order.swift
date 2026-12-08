// SPDX-License-Identifier: Apache-2.0
// A2: allObjects of the copy() of NSCountedSet(array:) of the numbers 1 to 9.
import Foundation
import ProbeKit

/// The text of each member, in order.
private func key(_ a: [Any]) -> [String] { a.map { ($0 as? NSNumber)?.stringValue ?? "?" } }

func probe_Foundation_NSSet_a2_counted_copy_9_order(_ r: Recorder) {
    let c = NSCountedSet(array: (1...9).map { NSNumber(value: $0) })
    let s = c.copy() as! NSSet
    r.record("order", key(s.allObjects))
}
