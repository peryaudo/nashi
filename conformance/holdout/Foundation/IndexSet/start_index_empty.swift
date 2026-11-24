// SPDX-License-Identifier: Apache-2.0
// startIndex equals endIndex in an empty set.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_start_index_empty(_ r: Recorder) {
    let s = IndexSet()
    r.record("equal", s.startIndex == s.endIndex)
}
