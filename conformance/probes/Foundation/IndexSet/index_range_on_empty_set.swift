// SPDX-License-Identifier: Apache-2.0
// indexRange(in:) on an empty set is empty and starts at startIndex.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_index_range_on_empty_set(_ r: Recorder) {
    let s = IndexSet(integersIn: 4..<4)
    let range = s.indexRange(in: 2..<50)
    r.record("isEmpty", range.isEmpty)
    r.record("lowerIsStart", range.lowerBound == s.startIndex)
}
