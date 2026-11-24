// SPDX-License-Identifier: Apache-2.0
// indexRange(in:) with a range without an upper bound runs to endIndex.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_index_range_generic_partial_from(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    let range = s.indexRange(in: 8...)
    r.record("members", Array(s[range]))
    r.record("upperIsEnd", range.upperBound == s.endIndex)
}
