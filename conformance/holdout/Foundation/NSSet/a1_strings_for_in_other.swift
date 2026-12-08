// SPDX-License-Identifier: Apache-2.0
// A1: whether the order of allObjects equals that of for-in for the strings p to w.
import Foundation
import ProbeKit

/// An NSSet made with init(array:) from NSString members.
private func sset(_ a: [String]) -> NSSet { NSSet(array: a.map { NSString(string: $0) }) }

/// The text of each member, in order.
private func key(_ a: [Any]) -> [String] { a.map { ($0 as? NSNumber)?.stringValue ?? ($0 as? String) ?? "?" } }

func probe_Foundation_NSSet_a1_strings_for_in_other(_ r: Recorder) {
    let s = sset(["p", "q", "r", "s", "t", "u", "v", "w"])
    let all = key(s.allObjects)
    var o: [Any] = []
    for x in s { o.append(x) }
    r.record("agree", key(o) == all)
}
