// SPDX-License-Identifier: Apache-2.0
// S6: the stop flag set at index 2 after passing it, in an indexes search.
import Foundation
import ProbeKit

/// An ordered set of strings made with init(array:).
private func oset(_ a: [String]) -> NSOrderedSet { NSOrderedSet(array: a) }

func probe_Foundation_NSOrderedSet_s6_indexes_stop_after_pass_other(_ r: Recorder) {
    let s = oset(["a", "b", "c", "d", "e"])
    let ix = s.indexes(options: [], ofObjectsPassingTest: { _, k, stop in
        if k == 2 { stop.pointee = true }
        return true
    })
    r.record("indexes", Array(ix))
}
