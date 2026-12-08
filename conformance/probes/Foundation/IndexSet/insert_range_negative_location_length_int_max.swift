// SPDX-License-Identifier: Apache-2.0
// Not stated in the documentation: insert(integersIn:) with -1..<(Int.max - 1) into IndexSet(): what set results.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_insert_range_negative_location_length_int_max(_ r: Recorder) {
    var set: IndexSet = IndexSet()
    set.insert(integersIn: -1..<(Int.max - 1))
    r.record("ranges", set.rangeView.map { [$0.lowerBound, $0.upperBound] })
    r.record("count", set.count)
    r.record("first", set.first)
    r.record("last", set.last)
    r.record("contains", [-1, 0, 1, 62, 63, 64].map { set.contains($0) })
}
