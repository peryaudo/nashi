// SPDX-License-Identifier: Apache-2.0
// S5: indexes(options: .reverse) passing nothing.
import Foundation
import ProbeKit

/// An ordered set of strings made with init(array:).
private func oset(_ a: [String]) -> NSOrderedSet { NSOrderedSet(array: a) }

func probe_Foundation_NSOrderedSet_s5_indexes_reverse_none(_ r: Recorder) {
    let s = oset(["a", "b", "c", "d"])
    let ix = s.indexes(options: .reverse, ofObjectsPassingTest: { x, _, _ in false })
    r.record("indexes", Array(ix))
    r.record("count", ix.count)
}
