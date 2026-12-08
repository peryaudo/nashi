// SPDX-License-Identifier: Apache-2.0
// V4: r, p is a subset of p, q, r.
import Foundation
import ProbeKit

/// An ordered set of strings made with init(array:).
private func oset(_ a: [String]) -> NSOrderedSet { NSOrderedSet(array: a) }

func probe_Foundation_NSOrderedSet_v4_subset_other_order_other(_ r: Recorder) {
    r.record("subset", oset(["r","p"]).isSubset(of: oset(["p","q","r"])))
}
