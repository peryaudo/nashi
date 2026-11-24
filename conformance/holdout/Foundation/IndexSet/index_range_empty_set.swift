// SPDX-License-Identifier: Apache-2.0
// indexRange(in:) on an empty set is empty.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_index_range_empty_set(_ r: Recorder) {
    let s = IndexSet()
    let range = s.indexRange(in: 0..<10)
    r.record("isEmpty", range.isEmpty)
    r.record("startsAtStart", range.lowerBound == s.startIndex)
}
