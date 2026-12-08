// SPDX-License-Identifier: Apache-2.0
// A2: allObjects of a mutable set of 1 to 34 added one by one, then 1 to 14 removed, leaving 20.
import Foundation
import ProbeKit

/// The text of each member, in order.
private func key(_ a: [Any]) -> [String] { a.map { ($0 as? NSNumber)?.stringValue ?? "?" } }

func probe_Foundation_NSSet_a2_added34_removed_to20_order(_ r: Recorder) {
    let s = NSMutableSet()
    for i in 1...34 { s.add(NSNumber(value: i)) }
    for i in 1...14 { s.remove(NSNumber(value: i)) }
    r.record("order", key(s.allObjects))
}
