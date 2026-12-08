// SPDX-License-Identifier: Apache-2.0
// A2: allObjects of the mutablecopy() of a counted set of 1 to 21 added one by one, then 1 to 17 removed, leaving 4.
import Foundation
import ProbeKit

/// The text of each member, in order.
private func key(_ a: [Any]) -> [String] { a.map { ($0 as? NSNumber)?.stringValue ?? "?" } }

func probe_Foundation_NSSet_a2_counted_added21_removed_to4_mutablecopy_order(_ r: Recorder) {
    let c = NSCountedSet()
    for i in 1...21 { c.add(NSNumber(value: i)) }
    for i in 1...17 { c.remove(NSNumber(value: i)) }
    let s = c.mutablecopy() as! NSSet
    r.record("order", key(s.allObjects))
}
