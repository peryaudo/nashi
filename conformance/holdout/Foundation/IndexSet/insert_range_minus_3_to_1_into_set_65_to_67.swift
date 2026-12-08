// SPDX-License-Identifier: Apache-2.0
// Not stated in the documentation: insert(integersIn: -3..<1) into IndexSet(integersIn: 65..<67).
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_insert_range_minus_3_to_1_into_set_65_to_67(_ r: Recorder) {
    var set: IndexSet = IndexSet(integersIn: 65..<67)
    set.insert(integersIn: -3..<1)
    r.record("ranges", set.rangeView.map { [$0.lowerBound, $0.upperBound] })
    r.record("count", set.count)
    r.record("first", set.first)
    r.record("last", set.last)
    r.record("contains", [-70, -3, -2, -1, 0, 1, 2, 3, 5, 9, 62, 63, 64, 65, 69, 100].map { set.contains($0) })
    r.record("members", set.count <= 256 ? Array(set) : nil)
}
