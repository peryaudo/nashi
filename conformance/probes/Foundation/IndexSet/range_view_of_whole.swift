// SPDX-License-Identifier: Apache-2.0
// rangeView(of:) over everything equals the plain range view's contents.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_range_view_of_whole(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    r.record("ranges", s.rangeView(of: 0..<100).map { [$0.lowerBound, $0.upperBound] })
    r.record("count", s.rangeView(of: 0..<100).count)
}
