// SPDX-License-Identifier: Apache-2.0
// E4: allObjects.count after one nextObject(), then nextObject().
import Foundation
import ProbeKit

/// An NSSet made with init(array:) from NSString members.
private func sset(_ a: [String]) -> NSSet { NSSet(array: a.map { NSString(string: $0) }) }

func probe_Foundation_NSSet_e4_enumerator_allobjects_after_one(_ r: Recorder) {
    let s = sset(["a", "b", "c"])
    let e = s.objectEnumerator()
    _ = e.nextObject()
    r.record("count", e.allObjects.count)
    r.record("next_is_nil", e.nextObject() == nil)
}
