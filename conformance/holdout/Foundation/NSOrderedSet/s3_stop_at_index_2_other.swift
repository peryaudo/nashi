// SPDX-License-Identifier: Apache-2.0
// S3: the stop flag set at index 2 with false answered there.
import Foundation
import ProbeKit

/// An ordered set of strings made with init(array:).
private func oset(_ a: [String]) -> NSOrderedSet { NSOrderedSet(array: a) }

func probe_Foundation_NSOrderedSet_s3_stop_at_index_2_other(_ r: Recorder) {
    let s = oset(["a", "b", "c", "d", "e"])
    var calls = 0
    let i = s.index([], ofObjectPassingTest: { _, k, stop in
        calls += 1
        if k == 2 { stop.pointee = true }
        return false
    })
    r.record("not_found", i == NSNotFound)
    r.record("calls", calls)
}
