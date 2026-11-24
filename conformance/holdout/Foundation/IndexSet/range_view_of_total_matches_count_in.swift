// SPDX-License-Identifier: Apache-2.0
// The lengths of rangeView(of:) sum to count(in:).
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_range_view_of_total_matches_count_in(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    r.record("total", s.rangeView(of: 3..<13).reduce(0) { $0 + $1.count })
    r.record("countIn", s.count(in: 3..<13))
}
