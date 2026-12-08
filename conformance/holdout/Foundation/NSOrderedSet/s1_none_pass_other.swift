// SPDX-License-Identifier: Apache-2.0
// S1: index(ofObjectPassingTest:) passing nothing on p, q.
import Foundation
import ProbeKit

/// An ordered set of strings made with init(array:).
private func oset(_ a: [String]) -> NSOrderedSet { NSOrderedSet(array: a) }

func probe_Foundation_NSOrderedSet_s1_none_pass_other(_ r: Recorder) {
    var calls = 0
    let i = oset(["p", "q"]).index(ofObjectPassingTest: { _, _, _ in calls += 1; return false })
    r.record("not_found", i == NSNotFound)
    r.record("calls", calls)
}
