// SPDX-License-Identifier: Apache-2.0
// A2: allObjects of the mutableCopy() of a mutable set to which 1 to 12 were added one by one.
import Foundation
import ProbeKit

/// The text of each member, in order.
private func key(_ a: [Any]) -> [String] { a.map { ($0 as? NSNumber)?.stringValue ?? "?" } }

func probe_Foundation_NSSet_a2_mset_added_mutablecopy_12_order(_ r: Recorder) {
    let m = NSMutableSet()
    for i in 1...12 { m.add(NSNumber(value: i)) }
    let s = m.mutableCopy() as! NSMutableSet
    r.record("order", key(s.allObjects))
}
