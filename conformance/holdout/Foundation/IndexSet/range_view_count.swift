// SPDX-License-Identifier: Apache-2.0
// The range view's count is the number of runs, not of members.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_range_view_count(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    r.record("ranges", s.rangeView.count)
    r.record("members", s.count)
}
