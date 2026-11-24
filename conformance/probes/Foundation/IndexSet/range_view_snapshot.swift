// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: a range view taken before a mutation keeps the old contents.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_range_view_snapshot(_ r: Recorder) {
    var s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    let view = s.rangeView
    s.insert(integersIn: 5..<7)
    r.record("view", view.map { [$0.lowerBound, $0.upperBound] })
    r.record("set", s.rangeView.map { [$0.lowerBound, $0.upperBound] })
}
