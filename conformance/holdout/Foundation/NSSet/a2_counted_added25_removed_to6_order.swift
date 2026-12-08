// SPDX-License-Identifier: Apache-2.0
// A2: allObjects of a counted set of 1 to 25 added one by one, then 1 to 19 removed, leaving 6.
import Foundation
import ProbeKit

/// The text of each member, in order.
private func key(_ a: [Any]) -> [String] { a.map { ($0 as? NSNumber)?.stringValue ?? "?" } }

func probe_Foundation_NSSet_a2_counted_added25_removed_to6_order(_ r: Recorder) {
    let s = NSCountedSet()
    for i in 1...25 { s.add(NSNumber(value: i)) }
    for i in 1...19 { s.remove(NSNumber(value: i)) }
    r.record("order", key(s.allObjects))
}
