// SPDX-License-Identifier: Apache-2.0
// rangeView read after mutations shows the merged and split runs.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_range_view_after_mutation(_ r: Recorder) {
    var s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    s.insert(integersIn: 5..<7)
    s.remove(2)
    r.record("ranges", s.rangeView.map { [$0.lowerBound, $0.upperBound] })
}
