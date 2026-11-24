// SPDX-License-Identifier: Apache-2.0
// count(in:) counts the members inside a half-open range.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_count_in_range_basic(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    r.record("count", s.count(in: 2..<9))
}
