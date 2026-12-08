// SPDX-License-Identifier: Apache-2.0
// A2: allObjects of the copy() of a mutable set to which 1 to 21 were added one by one.
import Foundation
import ProbeKit

/// The text of each member, in order.
private func key(_ a: [Any]) -> [String] { a.map { ($0 as? NSNumber)?.stringValue ?? "?" } }

func probe_Foundation_NSSet_a2_mset_copy_21_order(_ r: Recorder) {
    let m = NSMutableSet()
    for i in 1...21 { m.add(NSNumber(value: i)) }
    let s = m.copy() as! NSSet
    r.record("order", key(s.allObjects))
}
