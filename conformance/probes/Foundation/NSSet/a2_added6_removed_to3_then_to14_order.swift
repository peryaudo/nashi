// SPDX-License-Identifier: Apache-2.0
// A2: allObjects of a mutable set to which 1 to 6 were added, 1 to 3 removed, then 7 to 14 added.
import Foundation
import ProbeKit

/// The text of each member, in order.
private func key(_ a: [Any]) -> [String] { a.map { ($0 as? NSNumber)?.stringValue ?? "?" } }

func probe_Foundation_NSSet_a2_added6_removed_to3_then_to14_order(_ r: Recorder) {
    let s = NSMutableSet()
    for i in 1...6 { s.add(NSNumber(value: i)) }
    for i in 1...3 { s.remove(NSNumber(value: i)) }
    for i in 7...14 { s.add(NSNumber(value: i)) }
    r.record("order", key(s.allObjects))
}
