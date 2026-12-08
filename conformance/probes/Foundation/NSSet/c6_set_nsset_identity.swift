// SPDX-License-Identifier: Apache-2.0
// C6: NSSet(set:) from an NSSet: whether the result is the source, and isEqual with it.
import Foundation
import ProbeKit

/// An NSSet made with init(array:) from NSString members.
private func sset(_ a: [String]) -> NSSet { NSSet(array: a.map { NSString(string: $0) }) }

func probe_Foundation_NSSet_c6_set_nsset_identity(_ r: Recorder) {
    let src = sset(["a", "b"])
    let s = NSSet(set: src)
    r.record("identical", s === src)
    r.record("equal", s.isEqual(src))
}
