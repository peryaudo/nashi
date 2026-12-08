// SPDX-License-Identifier: Apache-2.0
// K9: allObjects bound to [Any] on a set of four: the count.
import Foundation
import ProbeKit

/// An NSSet made with init(array:) from NSString members.
private func sset(_ a: [String]) -> NSSet { NSSet(array: a.map { NSString(string: $0) }) }

func probe_Foundation_NSSet_k9_allobjects_type_other(_ r: Recorder) {
    let s = sset(["p", "q", "r", "s"])
    let a: [Any] = s.allObjects
    r.record("count", a.count)
}
