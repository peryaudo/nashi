// SPDX-License-Identifier: Apache-2.0
// The index before endIndex refers to the largest member.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_end_index_before_is_last(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    r.record("element", s[s.index(before: s.endIndex)])
    r.record("last", s.last)
}
