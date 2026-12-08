// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: init?(integersIn:) of a RangeSet made of empty ranges.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_init_rangeset_empty_ranges(_ r: Recorder) {
    let s = IndexSet(integersIn: RangeSet([3..<3, 7..<7]))
    r.record("isNil", s == nil)
    r.record("isEmpty", s?.isEmpty)
}
