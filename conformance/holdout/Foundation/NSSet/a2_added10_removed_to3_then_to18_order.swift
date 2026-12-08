// SPDX-License-Identifier: Apache-2.0
// A2: allObjects of a mutable set to which 1 to 10 were added, 1 to 7 removed, then 11 to 18 added.
import Foundation
import ProbeKit

/// The text of each member, in order.
private func key(_ a: [Any]) -> [String] { a.map { ($0 as? NSNumber)?.stringValue ?? "?" } }

func probe_Foundation_NSSet_a2_added10_removed_to3_then_to18_order(_ r: Recorder) {
    let s = NSMutableSet()
    for i in 1...10 { s.add(NSNumber(value: i)) }
    for i in 1...7 { s.remove(NSNumber(value: i)) }
    for i in 11...18 { s.add(NSNumber(value: i)) }
    r.record("order", key(s.allObjects))
}
