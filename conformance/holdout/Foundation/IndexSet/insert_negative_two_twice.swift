// SPDX-License-Identifier: Apache-2.0
// Not stated in the documentation: insert(-2) twice into IndexSet(integer: 7).
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_insert_negative_two_twice(_ r: Recorder) {
    var set: IndexSet = IndexSet(integer: 7)
    set.insert(-2)
    set.insert(-2)
    r.record("ranges", set.rangeView.map { [$0.lowerBound, $0.upperBound] })
    r.record("count", set.count)
    r.record("first", set.first)
    r.record("last", set.last)
    r.record("contains", [-70, -3, -2, -1, 0, 1, 2, 3, 5, 9, 62, 63, 64, 65, 69, 100].map { set.contains($0) })
    r.record("members", set.count <= 256 ? Array(set) : nil)
}
