// SPDX-License-Identifier: Apache-2.0
// C7: init(objects:) with r, s, s, t.
import Foundation
import ProbeKit

/// The text of a member: a string as it is, a number as its integer.
private func txt(_ x: Any) -> String {
    if let s = x as? String { return s }
    if let n = x as? NSNumber { return "\(n.intValue)" }
    return "?"
}

/// The members of an ordered set read by index, as text.
private func mem(_ s: NSOrderedSet) -> [String] { (0..<s.count).map { txt(s.object(at: $0)) } }

func probe_Foundation_NSOrderedSet_c7_objects_variadic_other(_ r: Recorder) {
    let s = NSOrderedSet(objects: "r", "s", "s", "t")
    r.record("members", mem(s))
}
