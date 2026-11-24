// SPDX-License-Identifier: Apache-2.0
// startIndex is below endIndex in a set with members.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_start_index_ordering(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    r.record("less", s.startIndex < s.endIndex)
    r.record("equal", s.startIndex == s.endIndex)
}
