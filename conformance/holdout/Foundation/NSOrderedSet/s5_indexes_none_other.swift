// SPDX-License-Identifier: Apache-2.0
// S5: indexes(ofObjectsPassingTest:) passing nothing on p, q, r.
import Foundation
import ProbeKit

/// An ordered set of strings made with init(array:).
private func oset(_ a: [String]) -> NSOrderedSet { NSOrderedSet(array: a) }

func probe_Foundation_NSOrderedSet_s5_indexes_none_other(_ r: Recorder) {
    let ix = oset(["p", "q", "r"]).indexes(ofObjectsPassingTest: { _, _, _ in false })
    r.record("count", ix.count)
}
