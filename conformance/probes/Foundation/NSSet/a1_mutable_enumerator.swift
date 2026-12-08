// SPDX-License-Identifier: Apache-2.0
// A1: whether the order of allObjects equals that of objectEnumerator(), for the mutable set.
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

/// The text of each member, in order.
private func key(_ a: [Any]) -> [String] { a.map { ($0 as? NSNumber)?.stringValue ?? ($0 as? String) ?? "?" } }

func probe_Foundation_NSSet_a1_mutable_enumerator(_ r: Recorder) {
    let s = NSMutableSet(array: ["a", "b", "c", "d", "e", "f", "g", "h"].map { str($0) })
    let all = key(s.allObjects)
    var o: [Any] = []
    let e = s.objectEnumerator()
    while let x = e.nextObject() { o.append(x) }
    r.record("agree", key(o) == all)
}
