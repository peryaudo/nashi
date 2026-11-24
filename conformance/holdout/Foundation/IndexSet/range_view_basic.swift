// SPDX-License-Identifier: Apache-2.0
// rangeView gives the runs of consecutive members as half-open ranges, in order.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_range_view_basic(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    r.record("ranges", s.rangeView.map { [$0.lowerBound, $0.upperBound] })
}
