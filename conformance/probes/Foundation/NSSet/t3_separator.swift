// SPDX-License-Identifier: Apache-2.0
// T3: description of the strings a to h: the code units between the first two members' texts.
import Foundation
import ProbeKit

/// An NSSet made with init(array:) from NSString members.
private func sset(_ a: [String]) -> NSSet { NSSet(array: a.map { NSString(string: $0) }) }

/// The UTF-16 code units of a text.
private func units(_ s: String) -> [Int] { s.utf16.map { Int($0) } }

/// The text of each member, in order.
private func key(_ a: [Any]) -> [String] { a.map { ($0 as? NSNumber)?.stringValue ?? ($0 as? String) ?? "?" } }

func probe_Foundation_NSSet_t3_separator(_ r: Recorder) {
    let s = sset(["a", "b", "c", "d", "e", "f", "g", "h"])
    let d = s.description as NSString
    let order = key(s.allObjects)
    let p0 = d.range(of: order[0]).location
    let p1 = d.range(of: order[1]).location
    if p0 != NSNotFound && p1 != NSNotFound && p1 > p0 + 1 {
        r.record("separator", units(d.substring(with: NSRange(location: p0 + 1, length: p1 - p0 - 1))))
    } else {
        r.record("separator", nil as [Int]?)
    }
}
