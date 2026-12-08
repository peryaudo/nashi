// SPDX-License-Identifier: Apache-2.0
// A2: allObjects of a mutable set to which 1 to 20 were added, 1 to 15 removed, then 21 to 30 added.
import Foundation
import ProbeKit

/// The text of each member, in order.
private func key(_ a: [Any]) -> [String] { a.map { ($0 as? NSNumber)?.stringValue ?? "?" } }

func probe_Foundation_NSSet_a2_added20_removed_to5_then_to30_order(_ r: Recorder) {
    let s = NSMutableSet()
    for i in 1...20 { s.add(NSNumber(value: i)) }
    for i in 1...15 { s.remove(NSNumber(value: i)) }
    for i in 21...30 { s.add(NSNumber(value: i)) }
    r.record("order", key(s.allObjects))
}
