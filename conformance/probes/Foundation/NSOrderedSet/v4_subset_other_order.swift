// SPDX-License-Identifier: Apache-2.0
// V4: b, a is a subset of a, b, c.
import Foundation
import ProbeKit

/// An ordered set of strings made with init(array:).
private func oset(_ a: [String]) -> NSOrderedSet { NSOrderedSet(array: a) }

func probe_Foundation_NSOrderedSet_v4_subset_other_order(_ r: Recorder) {
    r.record("subset", oset(["b","a"]).isSubset(of: oset(["a","b","c"])))
}
