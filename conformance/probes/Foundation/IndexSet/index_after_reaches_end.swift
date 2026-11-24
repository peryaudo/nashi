// SPDX-License-Identifier: Apache-2.0
// index(after:) of the last member's index is endIndex.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_index_after_reaches_end(_ r: Recorder) {
    let s = IndexSet(integer: 6)
    r.record("isEnd", s.index(after: s.startIndex) == s.endIndex)
}
