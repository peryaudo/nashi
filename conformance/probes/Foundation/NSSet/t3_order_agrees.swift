// SPDX-License-Identifier: Apache-2.0
// T3: description of the strings a to h: whether the members appear in the order of allObjects.
import Foundation
import ProbeKit

/// An NSSet made with init(array:) from NSString members.
private func sset(_ a: [String]) -> NSSet { NSSet(array: a.map { NSString(string: $0) }) }

/// The text of each member, in order.
private func key(_ a: [Any]) -> [String] { a.map { ($0 as? NSNumber)?.stringValue ?? ($0 as? String) ?? "?" } }

func probe_Foundation_NSSet_t3_order_agrees(_ r: Recorder) {
    let s = sset(["a", "b", "c", "d", "e", "f", "g", "h"])
    let d = s.description as NSString
    let order = key(s.allObjects)
    let positions = order.map { d.range(of: $0).location }
    r.record("agrees", positions == positions.sorted() && !positions.contains(NSNotFound))
}
