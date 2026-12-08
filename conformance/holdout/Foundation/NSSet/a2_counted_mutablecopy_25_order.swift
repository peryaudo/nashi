// SPDX-License-Identifier: Apache-2.0
// A2: allObjects of the mutableCopy() of NSCountedSet(array:) of the numbers 1 to 25.
import Foundation
import ProbeKit

/// The text of each member, in order.
private func key(_ a: [Any]) -> [String] { a.map { ($0 as? NSNumber)?.stringValue ?? "?" } }

func probe_Foundation_NSSet_a2_counted_mutablecopy_25_order(_ r: Recorder) {
    let c = NSCountedSet(array: (1...25).map { NSNumber(value: $0) })
    let s = c.mutableCopy() as! NSMutableSet
    r.record("order", key(s.allObjects))
}
