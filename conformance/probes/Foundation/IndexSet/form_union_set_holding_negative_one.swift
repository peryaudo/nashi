// SPDX-License-Identifier: Apache-2.0
// Not stated in the documentation: formUnion with IndexSet(integer: -1) into IndexSet(integer: 5): what set results.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_form_union_set_holding_negative_one(_ r: Recorder) {
    var set: IndexSet = IndexSet(integer: 5)
    set.formUnion(IndexSet(integer: -1))
    r.record("ranges", set.rangeView.map { [$0.lowerBound, $0.upperBound] })
    r.record("count", set.count)
    r.record("first", set.first)
    r.record("last", set.last)
    r.record("contains", [-1, 0, 1, 62, 63, 64].map { set.contains($0) })
}
