// SPDX-License-Identifier: Apache-2.0
// A2: allObjects of the copy() of NSCountedSet(array:) of the numbers 1 to 12.
import Foundation
import ProbeKit

/// The text of each member, in order.
private func key(_ a: [Any]) -> [String] { a.map { ($0 as? NSNumber)?.stringValue ?? "?" } }

func probe_Foundation_NSSet_a2_counted_copy_12_order(_ r: Recorder) {
    let c = NSCountedSet(array: (1...12).map { NSNumber(value: $0) })
    let s = c.copy() as! NSSet
    r.record("order", key(s.allObjects))
}
