// SPDX-License-Identifier: Apache-2.0
// rangeView(of:) inside one run gives the requested range itself.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_range_view_of_inside_run(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    r.record("ranges", s.rangeView(of: 2..<4).map { [$0.lowerBound, $0.upperBound] })
}
