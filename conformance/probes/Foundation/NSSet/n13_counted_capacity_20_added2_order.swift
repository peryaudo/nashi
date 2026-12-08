// SPDX-License-Identifier: Apache-2.0
// N13: allObjects of NSCountedSet(capacity: 20) after the integers 0 to 1 were added one by one.
import Foundation
import ProbeKit

/// The text of each member, in order.
private func key(_ a: [Any]) -> [String] { a.map { ($0 as? NSNumber)?.stringValue ?? "?" } }

func probe_Foundation_NSSet_n13_counted_capacity_20_added2_order(_ r: Recorder) {
    let s = NSCountedSet(capacity: 20)
    for i in 0..<2 { s.add(NSNumber(value: i)) }
    r.record("order", key(s.allObjects))
}
