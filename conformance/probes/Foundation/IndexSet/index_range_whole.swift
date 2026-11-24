// SPDX-License-Identifier: Apache-2.0
// indexRange(in:) over everything is startIndex to endIndex.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_index_range_whole(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    let range = s.indexRange(in: 0..<100)
    r.record("lowerIsStart", range.lowerBound == s.startIndex)
    r.record("upperIsEnd", range.upperBound == s.endIndex)
}
