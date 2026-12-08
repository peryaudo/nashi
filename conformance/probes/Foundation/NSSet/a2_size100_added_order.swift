// SPDX-License-Identifier: Apache-2.0
// A2: allObjects of a mutable set to which the numbers 1 to 100 were added one by one.
import Foundation
import ProbeKit

/// The text of each member, in order.
private func key(_ a: [Any]) -> [String] { a.map { ($0 as? NSNumber)?.stringValue ?? "?" } }

func probe_Foundation_NSSet_a2_size100_added_order(_ r: Recorder) {
    let s = NSMutableSet()
    for i in 1...100 { s.add(NSNumber(value: i)) }
    r.record("order", key(s.allObjects))
}
