// SPDX-License-Identifier: Apache-2.0
// A for-in loop over the range view sums to the member count.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_range_view_iterator_for_in(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    var total = 0
    for range in s.rangeView { total += range.count }
    r.record("total", total)
    r.record("count", s.count)
}
