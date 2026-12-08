// SPDX-License-Identifier: Apache-2.0
// A2: allObjects of a counted set of 1 to 13 added one by one, 1 to 10 removed, then 101 to 119 added.
import Foundation
import ProbeKit

/// The text of each member, in order.
private func key(_ a: [Any]) -> [String] { a.map { ($0 as? NSNumber)?.stringValue ?? "?" } }

func probe_Foundation_NSSet_a2_counted_added13_removed_to3_then_to22_order(_ r: Recorder) {
    let s = NSCountedSet()
    for i in 1...13 { s.add(NSNumber(value: i)) }
    for i in 1...10 { s.remove(NSNumber(value: i)) }
    for i in 101...119 { s.add(NSNumber(value: i)) }
    r.record("order", key(s.allObjects))
}
