// SPDX-License-Identifier: Apache-2.0
// T7: String(describing: s) of a set of one string: whether it equals description; the text where it does not.
import Foundation
import ProbeKit

/// An NSSet made with init(array:) from NSString members.
private func sset(_ a: [String]) -> NSSet { NSSet(array: a.map { NSString(string: $0) }) }

func probe_Foundation_NSSet_t7_string_describing(_ r: Recorder) {
    let s = sset(["a"])
    let t = String(describing: s)
    r.record("equal", t == s.description)
    r.record("text", t == s.description ? nil : t)
}
