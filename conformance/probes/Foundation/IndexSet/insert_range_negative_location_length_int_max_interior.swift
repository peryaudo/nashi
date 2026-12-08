// SPDX-License-Identifier: Apache-2.0
// Not stated in the documentation: insert(integersIn:) with -1..<(Int.max - 1) into IndexSet(): contains of interior values.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_insert_range_negative_location_length_int_max_interior(_ r: Recorder) {
    var set: IndexSet = IndexSet()
    set.insert(integersIn: -1..<(Int.max - 1))
    r.record("ranges", set.rangeView.map { [$0.lowerBound, $0.upperBound] })
    r.record("count", set.count)
    r.record("first", set.first)
    r.record("last", set.last)
    r.record("contains", [-70, -2, -1, 0, 1, 2, 5, 10, 62, 63, 64, 65, 100, 1000, 1 << 40, Int.max - 2, Int.max - 3].map { set.contains($0) })
    r.record("members", set.count <= 256 ? Array(set) : nil)
}
