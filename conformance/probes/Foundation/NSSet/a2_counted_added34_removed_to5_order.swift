// SPDX-License-Identifier: Apache-2.0
// A2: allObjects of a counted set of 1 to 34 added one by one, then 1 to 29 removed, leaving 5.
import Foundation
import ProbeKit

/// The text of each member, in order.
private func key(_ a: [Any]) -> [String] { a.map { ($0 as? NSNumber)?.stringValue ?? "?" } }

func probe_Foundation_NSSet_a2_counted_added34_removed_to5_order(_ r: Recorder) {
    let s = NSCountedSet()
    for i in 1...34 { s.add(NSNumber(value: i)) }
    for i in 1...29 { s.remove(NSNumber(value: i)) }
    r.record("order", key(s.allObjects))
}
