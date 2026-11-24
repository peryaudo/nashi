// SPDX-License-Identifier: Apache-2.0
// indexRange(in:) with ranges without a lower bound runs from startIndex.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_index_range_generic_partial_up_to(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    r.record("upTo3", Array(s[s.indexRange(in: ..<3)]))
    r.record("through3", Array(s[s.indexRange(in: ...3)]))
    r.record("gap", s.indexRange(in: 5...6).isEmpty)
}
