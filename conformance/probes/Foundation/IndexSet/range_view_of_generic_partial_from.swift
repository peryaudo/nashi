// SPDX-License-Identifier: Apache-2.0
// rangeView(of:) with a range without an upper bound runs to the last member.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_range_view_of_generic_partial_from(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    r.record("ranges", s.rangeView(of: 8...).map { [$0.lowerBound, $0.upperBound] })
    r.record("past", s.rangeView(of: 14...).count)
}
