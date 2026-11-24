// SPDX-License-Identifier: Apache-2.0
// rangeView(of:) whose lower bound lies in a gap starts at the next run.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_range_view_of_lower_bound_in_gap(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    r.record("ranges", s.rangeView(of: 6..<14).map { [$0.lowerBound, $0.upperBound] })
}
