// SPDX-License-Identifier: Apache-2.0
// S1: index(ofObjectPassingTest:) on the empty set: result and calls.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_s1_empty_set(_ r: Recorder) {
    let s = NSOrderedSet()
    var calls = 0
    let i = s.index(ofObjectPassingTest: { x, _, _ in
        calls += 1
        return true
    })
    r.record("index", i)
    r.record("not_found", i == NSNotFound)
    r.record("calls", calls)
}
