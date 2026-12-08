// SPDX-License-Identifier: Apache-2.0
// T4: whether debugDescription equals description.
import Foundation
import ProbeKit

/// An ordered set of strings made with init(array:).
private func oset(_ a: [String]) -> NSOrderedSet { NSOrderedSet(array: a) }

func probe_Foundation_NSOrderedSet_t4_debug_description_equal(_ r: Recorder) {
    let s = oset(["a", "b"])
    r.record("equal", s.debugDescription == s.description)
    r.record("text", s.debugDescription)
}
