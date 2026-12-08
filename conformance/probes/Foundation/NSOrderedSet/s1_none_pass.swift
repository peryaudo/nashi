// SPDX-License-Identifier: Apache-2.0
// S1: index(ofObjectPassingTest:) with a block that passes nothing.
import Foundation
import ProbeKit

/// An ordered set of strings made with init(array:).
private func oset(_ a: [String]) -> NSOrderedSet { NSOrderedSet(array: a) }

func probe_Foundation_NSOrderedSet_s1_none_pass(_ r: Recorder) {
    let s = oset(["a", "b", "c", "d"])
    var calls = 0
    let i = s.index(ofObjectPassingTest: { x, _, _ in
        calls += 1
        return false
    })
    r.record("index", i)
    r.record("not_found", i == NSNotFound)
    r.record("calls", calls)
}
