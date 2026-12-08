// SPDX-License-Identifier: Apache-2.0
// E4: objectEnumerator() on a set of three: non-nil answers, then the answer after that, twice.
import Foundation
import ProbeKit

/// An NSSet made with init(array:) from NSString members.
private func sset(_ a: [String]) -> NSSet { NSSet(array: a.map { NSString(string: $0) }) }

func probe_Foundation_NSSet_e4_enumerator_three(_ r: Recorder) {
    let s = sset(["a", "b", "c"])
    let e = s.objectEnumerator()
    var n = 0
    while e.nextObject() != nil { n += 1 }
    r.record("answers", n)
    r.record("after_is_nil", e.nextObject() == nil)
    r.record("after_again_is_nil", e.nextObject() == nil)
}
