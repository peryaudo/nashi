// SPDX-License-Identifier: Apache-2.0
// N13: allObjects of NSMutableSet(capacity: 13) after the integers 0 to 6 were added one by one.
import Foundation
import ProbeKit

/// The text of each member, in order.
private func key(_ a: [Any]) -> [String] { a.map { ($0 as? NSNumber)?.stringValue ?? "?" } }

func probe_Foundation_NSSet_n13_capacity_13_order(_ r: Recorder) {
    let s = NSMutableSet(capacity: 13)
    for i in 0...6 { s.add(NSNumber(value: i)) }
    r.record("order", key(s.allObjects))
}
