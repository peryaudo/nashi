// SPDX-License-Identifier: Apache-2.0
// A2: allObjects of a mutable set to which 1 to 12 were added, 1 to 8 removed, then 13 to 20 added.
import Foundation
import ProbeKit

/// The text of each member, in order.
private func key(_ a: [Any]) -> [String] { a.map { ($0 as? NSNumber)?.stringValue ?? "?" } }

func probe_Foundation_NSSet_a2_added12_removed_to4_then_to20_order(_ r: Recorder) {
    let s = NSMutableSet()
    for i in 1...12 { s.add(NSNumber(value: i)) }
    for i in 1...8 { s.remove(NSNumber(value: i)) }
    for i in 13...20 { s.add(NSNumber(value: i)) }
    r.record("order", key(s.allObjects))
}
