// SPDX-License-Identifier: Apache-2.0
// V5: whether hashValue equals hash.
import Foundation
import ProbeKit

/// An ordered set of strings made with init(array:).
private func oset(_ a: [String]) -> NSOrderedSet { NSOrderedSet(array: a) }

func probe_Foundation_NSOrderedSet_v5_hashvalue_equals_hash(_ r: Recorder) {
    let s = oset(["a", "b"])
    r.record("equal", s.hashValue == s.hash)
}
