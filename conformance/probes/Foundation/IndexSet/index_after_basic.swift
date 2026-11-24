// SPDX-License-Identifier: Apache-2.0
// index(after:) moves to the next member within a range.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_index_after_basic(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    r.record("element", s[s.index(after: s.startIndex)])
}
