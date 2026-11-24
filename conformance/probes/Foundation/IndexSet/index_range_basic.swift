// SPDX-License-Identifier: Apache-2.0
// indexRange(in:) covers the members inside the range of integers.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_index_range_basic(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    let range = s.indexRange(in: 2..<9)
    r.record("isEmpty", range.isEmpty)
    r.record("members", Array(s[range]))
}
