// SPDX-License-Identifier: Apache-2.0
// V4: a, b is a subset of a, b.
import Foundation
import ProbeKit

/// An ordered set of strings made with init(array:).
private func oset(_ a: [String]) -> NSOrderedSet { NSOrderedSet(array: a) }

func probe_Foundation_NSOrderedSet_v4_subset_equal(_ r: Recorder) {
    r.record("subset", oset(["a","b"]).isSubset(of: oset(["a","b"])))
}
