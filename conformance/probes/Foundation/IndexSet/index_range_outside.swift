// SPDX-License-Identifier: Apache-2.0
// indexRange(in:) is empty for integers below the first or above the last member.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_index_range_outside(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    r.record("below", s.indexRange(in: 0..<1).isEmpty)
    r.record("above", s.indexRange(in: 14..<30).isEmpty)
}
