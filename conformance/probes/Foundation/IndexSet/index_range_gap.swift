// SPDX-License-Identifier: Apache-2.0
// indexRange(in:) is empty for integers that lie in a gap.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_index_range_gap(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    let range = s.indexRange(in: 5..<7)
    r.record("isEmpty", range.isEmpty)
    r.record("members", Array(s[range]))
}
