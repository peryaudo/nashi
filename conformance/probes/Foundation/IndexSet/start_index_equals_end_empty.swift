// SPDX-License-Identifier: Apache-2.0
// startIndex equals endIndex in a set made from an empty range.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_start_index_equals_end_empty(_ r: Recorder) {
    let s = IndexSet(integersIn: 4..<4)
    r.record("equal", s.startIndex == s.endIndex)
}
