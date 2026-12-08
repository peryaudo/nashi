// SPDX-License-Identifier: Apache-2.0
// Q2: index(of:) of "q" in p, q, r.
import Foundation
import ProbeKit

/// An ordered set of strings made with init(array:).
private func oset(_ a: [String]) -> NSOrderedSet { NSOrderedSet(array: a) }

func probe_Foundation_NSOrderedSet_q2_index_of_member_other(_ r: Recorder) {
    let i = oset(["p", "q", "r"]).index(of: "q")
    r.record("index", i)
    r.record("not_found", i == NSNotFound)
}
