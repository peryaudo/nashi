// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: which empty range indexRange(in:) returns for a gap.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_index_range_gap_bounds(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    let range = s.indexRange(in: 5..<7)
    let indexOf4 = s.index(s.startIndex, offsetBy: 3)
    let indexOf7 = s.index(s.startIndex, offsetBy: 4)
    r.record("isEmpty", range.isEmpty)
    r.record("lowerIsStart", range.lowerBound == s.startIndex)
    r.record("lowerIsEnd", range.lowerBound == s.endIndex)
    r.record("lowerIsIndexOf4", range.lowerBound == indexOf4)
    r.record("lowerIsIndexOf7", range.lowerBound == indexOf7)
    r.record("lowerDescription", range.lowerBound.description)
}
