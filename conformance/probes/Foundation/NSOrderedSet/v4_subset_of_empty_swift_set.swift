// SPDX-License-Identifier: Apache-2.0
// V4: a, b is a subset of the empty Swift set.
import Foundation
import ProbeKit

/// An ordered set of strings made with init(array:).
private func oset(_ a: [String]) -> NSOrderedSet { NSOrderedSet(array: a) }

func probe_Foundation_NSOrderedSet_v4_subset_of_empty_swift_set(_ r: Recorder) {
    r.record("subset", oset(["a", "b"]).isSubset(of: Set<AnyHashable>()))
}
