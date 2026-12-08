// SPDX-License-Identifier: Apache-2.0
// T4: whether String(describing:) equals description.
import Foundation
import ProbeKit

/// An ordered set of strings made with init(array:).
private func oset(_ a: [String]) -> NSOrderedSet { NSOrderedSet(array: a) }

func probe_Foundation_NSOrderedSet_t4_string_describing_equal(_ r: Recorder) {
    let s = oset(["a", "b"])
    r.record("equal", String(describing: s) == s.description)
}
