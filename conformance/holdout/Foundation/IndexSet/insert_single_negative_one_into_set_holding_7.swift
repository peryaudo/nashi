// SPDX-License-Identifier: Apache-2.0
// Not stated in the documentation: insert(-1) into IndexSet(integer: 7): ranges, first, last, contains.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_insert_single_negative_one_into_set_holding_7(_ r: Recorder) {
    var set: IndexSet = IndexSet(integer: 7)
    set.insert(-1)
    r.record("ranges", set.rangeView.map { [$0.lowerBound, $0.upperBound] })
    r.record("count", set.count)
    r.record("first", set.first)
    r.record("last", set.last)
    r.record("contains", [-70, -3, -2, -1, 0, 1, 2, 3, 5, 9, 62, 63, 64, 65, 69, 100].map { set.contains($0) })
    r.record("members", set.count <= 256 ? Array(set) : nil)
}
