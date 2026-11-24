// SPDX-License-Identifier: Apache-2.0
// The range view's index(before:) undoes index(after:).
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_range_view_index_round_trip(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    let view = s.rangeView
    r.record("back", view.index(before: view.index(after: view.startIndex)) == view.startIndex)
}
