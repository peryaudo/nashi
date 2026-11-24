// SPDX-License-Identifier: Apache-2.0
// index(before:) undoes index(after:).
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_index_before_after_round_trip(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    let i = s.index(after: s.startIndex)
    r.record("backAtStart", s.index(before: i) == s.startIndex)
    r.record("forwardAgain", s.index(after: s.index(before: i)) == i)
}
