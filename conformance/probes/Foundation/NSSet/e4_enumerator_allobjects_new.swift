// SPDX-License-Identifier: Apache-2.0
// E4: allObjects.count of a new enumerator of a set of three.
import Foundation
import ProbeKit

/// An NSSet made with init(array:) from NSString members.
private func sset(_ a: [String]) -> NSSet { NSSet(array: a.map { NSString(string: $0) }) }

func probe_Foundation_NSSet_e4_enumerator_allobjects_new(_ r: Recorder) {
    let s = sset(["a", "b", "c"])
    r.record("count", s.objectEnumerator().allObjects.count)
}
