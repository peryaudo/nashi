// SPDX-License-Identifier: Apache-2.0
// Not stated in the documentation: remove(-1) from -1..<65 (built with insert(integersIn:)).
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_remove_negative_one_from_range_from_negative_one(_ r: Recorder) {
    var set: IndexSet = IndexSet()
    set.insert(integersIn: -1..<65)
    set.remove(-1)
    r.record("ranges", set.rangeView.map { [$0.lowerBound, $0.upperBound] })
    r.record("count", set.count)
    r.record("first", set.first)
    r.record("last", set.last)
    r.record("contains", [-70, -2, -1, 0, 1, 2, 5, 10, 62, 63, 64, 65, 100].map { set.contains($0) })
    r.record("members", set.count <= 256 ? Array(set) : nil)
}
