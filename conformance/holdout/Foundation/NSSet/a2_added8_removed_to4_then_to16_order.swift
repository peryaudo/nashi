// SPDX-License-Identifier: Apache-2.0
// A2: allObjects of a mutable set to which 1 to 8 were added, 1 to 4 removed, then 9 to 16 added.
import Foundation
import ProbeKit

/// The text of each member, in order.
private func key(_ a: [Any]) -> [String] { a.map { ($0 as? NSNumber)?.stringValue ?? "?" } }

func probe_Foundation_NSSet_a2_added8_removed_to4_then_to16_order(_ r: Recorder) {
    let s = NSMutableSet()
    for i in 1...8 { s.add(NSNumber(value: i)) }
    for i in 1...4 { s.remove(NSNumber(value: i)) }
    for i in 9...16 { s.add(NSNumber(value: i)) }
    r.record("order", key(s.allObjects))
}
