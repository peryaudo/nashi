// SPDX-License-Identifier: Apache-2.0
// Not stated in the documentation: insert(-1), insert(integersIn: -1..<65), then formUnion(IndexSet(integer: 3)).
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_form_union_after_overlapping_insert(_ r: Recorder) {
    var set: IndexSet = IndexSet()
    set.insert(-1)
    set.insert(integersIn: -1..<65)
    set.formUnion(IndexSet(integer: 3))
    r.record("ranges", set.rangeView.map { [$0.lowerBound, $0.upperBound] })
    r.record("count", set.count)
    r.record("first", set.first)
    r.record("last", set.last)
    r.record("contains", [-70, -3, -2, -1, 0, 1, 2, 3, 5, 9, 62, 63, 64, 65, 69, 100].map { set.contains($0) })
    r.record("members", set.count <= 256 ? Array(set) : nil)
}
