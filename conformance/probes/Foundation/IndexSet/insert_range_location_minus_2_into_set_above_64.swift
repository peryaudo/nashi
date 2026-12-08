// SPDX-License-Identifier: Apache-2.0
// Not stated in the documentation: insert(integersIn:) with -2..<3 into IndexSet holding 100..<103: whether the members already held change the rule.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_insert_range_location_minus_2_into_set_above_64(_ r: Recorder) {
    var set: IndexSet = IndexSet(integersIn: 100..<103)
    set.insert(integersIn: -2..<3)
    r.record("ranges", set.rangeView.map { [$0.lowerBound, $0.upperBound] })
    r.record("count", set.count)
    r.record("first", set.first)
    r.record("last", set.last)
    r.record("contains", [-70, -2, -1, 0, 1, 2, 5, 10, 62, 63, 64, 65, 100, 101, 102, 103].map { set.contains($0) })
    r.record("members", set.count <= 256 ? Array(set) : nil)
}
