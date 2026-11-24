// SPDX-License-Identifier: Apache-2.0
// insert(integersIn:) over existing ranges merges them into one.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_insert_range_overlapping(_ r: Recorder) {
    var s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    s.insert(integersIn: 3..<10)
    r.record("ranges", s.rangeView.map { [$0.lowerBound, $0.upperBound] })
    r.record("count", s.count)
}
