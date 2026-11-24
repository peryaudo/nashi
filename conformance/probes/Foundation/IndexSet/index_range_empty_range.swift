// SPDX-License-Identifier: Apache-2.0
// indexRange(in:) of an empty range of integers is empty.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_index_range_empty_range(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    r.record("isEmpty", s.indexRange(in: 2..<2).isEmpty)
}
