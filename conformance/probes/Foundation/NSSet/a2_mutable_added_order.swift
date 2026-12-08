// SPDX-License-Identifier: Apache-2.0
// A2: allObjects of a mutable set to which the numbers 1 to 8 were added one by one, as it comes.
import Foundation
import ProbeKit

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

/// The text of each member, in order.
private func key(_ a: [Any]) -> [String] { a.map { ($0 as? NSNumber)?.stringValue ?? ($0 as? String) ?? "?" } }

func probe_Foundation_NSSet_a2_mutable_added_order(_ r: Recorder) {
    let m = NSMutableSet()
    for i in 1...8 { m.add(num(i)) }
    r.record("order", key(m.allObjects))
}
