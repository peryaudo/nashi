// SPDX-License-Identifier: Apache-2.0
// A set of one integer is one range of length one.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_init_integer_range_view(_ r: Recorder) {
    let s = IndexSet(integer: 5)
    r.record("ranges", s.rangeView.map { [$0.lowerBound, $0.upperBound] })
}
