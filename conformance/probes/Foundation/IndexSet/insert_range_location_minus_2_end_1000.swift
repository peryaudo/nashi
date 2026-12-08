// SPDX-License-Identifier: Apache-2.0
// Not stated in the documentation: insert(integersIn:) with -2..<1000 into IndexSet(): which integers the set holds (ends far past 64).
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_insert_range_location_minus_2_end_1000(_ r: Recorder) {
    var set: IndexSet = IndexSet()
    set.insert(integersIn: -2..<1000)
    r.record("ranges", set.rangeView.map { [$0.lowerBound, $0.upperBound] })
    r.record("count", set.count)
    r.record("first", set.first)
    r.record("last", set.last)
    r.record("contains", [-70, -2, -1, 0, 1, 2, 5, 10, 62, 63, 64, 65, 100, 999, 1000].map { set.contains($0) })
    r.record("members", set.count <= 256 ? Array(set) : nil)
}
