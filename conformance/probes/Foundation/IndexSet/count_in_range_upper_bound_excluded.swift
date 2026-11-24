// SPDX-License-Identifier: Apache-2.0
// count(in:) excludes the upper bound of a half-open range.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_count_in_range_upper_bound_excluded(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    r.record("upTo7", s.count(in: 4..<7))
    r.record("upTo8", s.count(in: 4..<8))
}
