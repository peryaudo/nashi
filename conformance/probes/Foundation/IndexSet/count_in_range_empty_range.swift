// SPDX-License-Identifier: Apache-2.0
// count(in:) of an empty range is zero.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_count_in_range_empty_range(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    r.record("count", s.count(in: 3..<3))
}
