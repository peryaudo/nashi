// SPDX-License-Identifier: Apache-2.0
// rangeView(of:) gives the runs clipped to a half-open range.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_range_view_of_basic(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    r.record("ranges", s.rangeView(of: 2..<9).map { [$0.lowerBound, $0.upperBound] })
}
