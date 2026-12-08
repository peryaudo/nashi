// SPDX-License-Identifier: Apache-2.0
// C10: the class and mutability of NSMutableOrderedSet(objects: "a", "b").
import Foundation
import ProbeKit

/// The text of a member: a string as it is, a number as its integer.
private func txt(_ x: Any) -> String {
    if let s = x as? String { return s }
    if let n = x as? NSNumber { return "\(n.intValue)" }
    return "?"
}

func probe_Foundation_NSOrderedSet_c10_mutable_class_init_objects(_ r: Recorder) {
    let m = NSMutableOrderedSet(objects: "a", "b")
    r.record("is_mutable", m.isKind(of: NSMutableOrderedSet.self))
    m.add("z")
    r.record("last", m.lastObject.map { txt($0) } ?? "")
}
