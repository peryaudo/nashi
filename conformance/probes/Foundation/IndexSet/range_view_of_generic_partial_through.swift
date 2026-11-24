// SPDX-License-Identifier: Apache-2.0
// rangeView(of:) with ranges without a lower bound runs from the first member.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_range_view_of_generic_partial_through(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    r.record("through2", s.rangeView(of: ...2).map { [$0.lowerBound, $0.upperBound] })
    r.record("upTo8", s.rangeView(of: ..<8).map { [$0.lowerBound, $0.upperBound] })
}
