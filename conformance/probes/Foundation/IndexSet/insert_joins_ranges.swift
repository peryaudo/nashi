// SPDX-License-Identifier: Apache-2.0
// insert of the one missing integer between two ranges joins them.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_insert_joins_ranges(_ r: Recorder) {
    var s: IndexSet = [1, 2, 4, 5]
    s.insert(3)
    r.record("ranges", s.rangeView.map { [$0.lowerBound, $0.upperBound] })
}
