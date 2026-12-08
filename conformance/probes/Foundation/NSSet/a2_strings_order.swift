// SPDX-License-Identifier: Apache-2.0
// A2: allObjects of the strings a to h, as it comes.
import Foundation
import ProbeKit

/// An NSSet made with init(array:) from NSString members.
private func sset(_ a: [String]) -> NSSet { NSSet(array: a.map { NSString(string: $0) }) }

/// The text of each member, in order.
private func key(_ a: [Any]) -> [String] { a.map { ($0 as? NSNumber)?.stringValue ?? ($0 as? String) ?? "?" } }

func probe_Foundation_NSSet_a2_strings_order(_ r: Recorder) {
    let s = sset(["a", "b", "c", "d", "e", "f", "g", "h"])
    r.record("order", key(s.allObjects))
}
