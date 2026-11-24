// SPDX-License-Identifier: Apache-2.0
// rangeView(of:) with a closed range clips at its upper bound inclusively.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_range_view_of_generic_closed(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    r.record("ranges", s.rangeView(of: 2...8).map { [$0.lowerBound, $0.upperBound] })
}
