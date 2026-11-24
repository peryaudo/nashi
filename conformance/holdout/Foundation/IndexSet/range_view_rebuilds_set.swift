// SPDX-License-Identifier: Apache-2.0
// Inserting every range of the range view rebuilds the set.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_range_view_rebuilds_set(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    var t = IndexSet()
    for range in s.rangeView { t.insert(integersIn: range) }
    r.record("equal", t == s)
}
