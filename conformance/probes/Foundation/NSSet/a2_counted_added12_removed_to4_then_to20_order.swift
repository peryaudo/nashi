// SPDX-License-Identifier: Apache-2.0
// A2: allObjects of a counted set of 1 to 12 added one by one, 1 to 8 removed, then 101 to 116 added.
import Foundation
import ProbeKit

/// The text of each member, in order.
private func key(_ a: [Any]) -> [String] { a.map { ($0 as? NSNumber)?.stringValue ?? "?" } }

func probe_Foundation_NSSet_a2_counted_added12_removed_to4_then_to20_order(_ r: Recorder) {
    let s = NSCountedSet()
    for i in 1...12 { s.add(NSNumber(value: i)) }
    for i in 1...8 { s.remove(NSNumber(value: i)) }
    for i in 101...116 { s.add(NSNumber(value: i)) }
    r.record("order", key(s.allObjects))
}
