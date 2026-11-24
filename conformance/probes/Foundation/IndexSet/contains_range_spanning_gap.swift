// SPDX-License-Identifier: Apache-2.0
// contains(integersIn:) with a range is false when some integer of it is missing.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_contains_range_spanning_gap(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    r.record("spansGap", s.contains(integersIn: 3..<8))
    r.record("pastRunEnd", s.contains(integersIn: 7..<11))
}
