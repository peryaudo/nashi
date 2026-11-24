// SPDX-License-Identifier: Apache-2.0
// Consecutive members of a literal are held as one range.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_array_literal_consecutive_form_one_range(_ r: Recorder) {
    let s: IndexSet = [3, 4, 5, 6]
    r.record("ranges", s.rangeView.map { [$0.lowerBound, $0.upperBound] })
}
