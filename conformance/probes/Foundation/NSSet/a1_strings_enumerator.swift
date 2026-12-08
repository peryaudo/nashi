// SPDX-License-Identifier: Apache-2.0
// A1: whether the order of allObjects equals that of objectEnumerator(), for the strings set.
import Foundation
import ProbeKit

/// An NSSet made with init(array:) from NSString members.
private func sset(_ a: [String]) -> NSSet { NSSet(array: a.map { NSString(string: $0) }) }

/// The text of each member, in order.
private func key(_ a: [Any]) -> [String] { a.map { ($0 as? NSNumber)?.stringValue ?? ($0 as? String) ?? "?" } }

func probe_Foundation_NSSet_a1_strings_enumerator(_ r: Recorder) {
    let s = sset(["a", "b", "c", "d", "e", "f", "g", "h"])
    let all = key(s.allObjects)
    var o: [Any] = []
    let e = s.objectEnumerator()
    while let x = e.nextObject() { o.append(x) }
    r.record("agree", key(o) == all)
}
