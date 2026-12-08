// SPDX-License-Identifier: Apache-2.0
// Q2: index(of:) of an absent string.
import Foundation
import ProbeKit

/// An ordered set of strings made with init(array:).
private func oset(_ a: [String]) -> NSOrderedSet { NSOrderedSet(array: a) }

func probe_Foundation_NSOrderedSet_q2_index_of_absent(_ r: Recorder) {
    let i = oset(["a", "b", "c"]).index(of: "z")
    r.record("index", i)
    r.record("not_found", i == NSNotFound)
}
