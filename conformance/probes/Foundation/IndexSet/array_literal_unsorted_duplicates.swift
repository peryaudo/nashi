// SPDX-License-Identifier: Apache-2.0
// An array literal with duplicates in any order gives a sorted set of unique members.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_array_literal_unsorted_duplicates(_ r: Recorder) {
    let s: IndexSet = [5, 1, 5, 3, 1]
    r.record("members", Array(s))
    r.record("count", s.count)
}
