// SPDX-License-Identifier: Apache-2.0
// count(in:) agrees with the size of the filtered set over the same range.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_count_in_range_matches_filter(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    r.record("count", s.count(in: 3..<10))
    r.record("filtered", s.filteredIndexSet(in: 3..<10) { _ in true }.count)
}
