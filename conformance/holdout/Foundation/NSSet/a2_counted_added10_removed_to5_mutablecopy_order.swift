// SPDX-License-Identifier: Apache-2.0
// A2: allObjects of the mutablecopy() of a counted set of 1 to 10 added one by one, then 1 to 5 removed, leaving 5.
import Foundation
import ProbeKit

/// The text of each member, in order.
private func key(_ a: [Any]) -> [String] { a.map { ($0 as? NSNumber)?.stringValue ?? "?" } }

func probe_Foundation_NSSet_a2_counted_added10_removed_to5_mutablecopy_order(_ r: Recorder) {
    let c = NSCountedSet()
    for i in 1...10 { c.add(NSNumber(value: i)) }
    for i in 1...5 { c.remove(NSNumber(value: i)) }
    let s = c.mutablecopy() as! NSSet
    r.record("order", key(s.allObjects))
}
