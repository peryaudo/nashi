// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: the type and contents of the value of the custom mirror's
// first child.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_mirror_child_value(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    let value = Mirror(reflecting: s).children.first?.value
    r.record("present", value != nil)
    r.record("isRangeArray", value is [Range<Int>])
    r.record("rangeArray", (value as? [Range<Int>])?.map { [$0.lowerBound, $0.upperBound] })
    r.record("isClosedRangeArray", value is [ClosedRange<Int>])
    r.record("closedRangeArray", (value as? [ClosedRange<Int>])?.map { [$0.lowerBound, $0.upperBound] })
    r.record("isRangeView", value is IndexSet.RangeView)
    r.record("rangeView", (value as? IndexSet.RangeView)?.map { [$0.lowerBound, $0.upperBound] })
}
