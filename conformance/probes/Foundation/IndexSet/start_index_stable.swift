// SPDX-License-Identifier: Apache-2.0
// Reading startIndex twice gives equal indexes.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_start_index_stable(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    r.record("equal", s.startIndex == s.startIndex)
    r.record("element", s[s.startIndex])
}
