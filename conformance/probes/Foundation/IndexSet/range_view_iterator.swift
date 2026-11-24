// SPDX-License-Identifier: Apache-2.0
// The range view's iterator gives each run and then nil.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_range_view_iterator(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    var it = s.rangeView.makeIterator()
    var out: [[Int]] = []
    while let range = it.next() { out.append([range.lowerBound, range.upperBound]) }
    r.record("ranges", out)
    r.record("afterEnd", it.next().map { [$0.lowerBound, $0.upperBound] })
}
