// SPDX-License-Identifier: Apache-2.0
// The slice of indexRange(in:) has as many members as count(in:) reports.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_index_range_matches_count_in(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    r.record("sliceCount", s[s.indexRange(in: 3..<13)].count)
    r.record("countIn", s.count(in: 3..<13))
}
