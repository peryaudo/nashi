// SPDX-License-Identifier: Apache-2.0
// indexRange(in:) with a closed range includes its upper bound.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_index_range_generic_closed(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    r.record("members", Array(s[s.indexRange(in: 2...8)]))
    r.record("single", Array(s[s.indexRange(in: 13...13)]))
}
