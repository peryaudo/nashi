// SPDX-License-Identifier: Apache-2.0
// A2: allObjects of that mutable set after 3 is removed and added again, as it comes.
import Foundation
import ProbeKit

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

/// The text of each member, in order.
private func key(_ a: [Any]) -> [String] { a.map { ($0 as? NSNumber)?.stringValue ?? ($0 as? String) ?? "?" } }

func probe_Foundation_NSSet_a2_mutable_readded_order(_ r: Recorder) {
    let m = NSMutableSet()
    for i in 1...8 { m.add(num(i)) }
    m.remove(num(3))
    m.add(num(3))
    r.record("order", key(m.allObjects))
}
