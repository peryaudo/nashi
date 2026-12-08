// SPDX-License-Identifier: Apache-2.0
// A1: set of x, y: count and sorted members.
import Foundation
import ProbeKit

/// The text of a member: a string as it is, a number as its integer.
private func txt(_ x: Any) -> String {
    if let s = x as? String { return s }
    if let n = x as? NSNumber { return "\(n.intValue)" }
    return "?"
}

/// An ordered set of strings made with init(array:).
private func oset(_ a: [String]) -> NSOrderedSet { NSOrderedSet(array: a) }

func probe_Foundation_NSOrderedSet_a1_set_other(_ r: Recorder) {
    let st = oset(["y", "x"]).set
    r.record("count", st.count)
    r.record("sorted", st.map { txt($0) }.sorted())
}
