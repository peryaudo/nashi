// SPDX-License-Identifier: Apache-2.0
// The range view can be walked backwards.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_range_view_reversed(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    r.record("ranges", s.rangeView.reversed().map { [$0.lowerBound, $0.upperBound] })
}
