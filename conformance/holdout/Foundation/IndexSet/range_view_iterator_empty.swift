// SPDX-License-Identifier: Apache-2.0
// The iterator of an empty range view ends at once.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_range_view_iterator_empty(_ r: Recorder) {
    var it = IndexSet().rangeView.makeIterator()
    r.record("isNil", it.next() == nil)
}
