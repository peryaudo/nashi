// SPDX-License-Identifier: Apache-2.0
// Not stated in the documentation: formUnion with IndexSet(integer: -1) into IndexSet([9, 70]).
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_form_union_set_holding_negative_one_into_9_and_70(_ r: Recorder) {
    var set: IndexSet = IndexSet()
    set = IndexSet([9, 70])
    set.formUnion(IndexSet(integer: -1))
    r.record("ranges", set.rangeView.map { [$0.lowerBound, $0.upperBound] })
    r.record("count", set.count)
    r.record("first", set.first)
    r.record("last", set.last)
    r.record("contains", [-70, -3, -2, -1, 0, 1, 2, 3, 5, 9, 62, 63, 64, 65, 69, 100].map { set.contains($0) })
    r.record("members", set.count <= 256 ? Array(set) : nil)
}
