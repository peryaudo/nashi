// SPDX-License-Identifier: Apache-2.0
// insert(integersIn:) with a closed range that fills a gap joins the ranges.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_insert_generic_bridges_gap(_ r: Recorder) {
    var s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    s.insert(integersIn: 5...6)
    r.record("ranges", s.rangeView.map { [$0.lowerBound, $0.upperBound] })
}
