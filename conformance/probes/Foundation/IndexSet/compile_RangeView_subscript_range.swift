// SPDX-License-Identifier: Apache-2.0
// Compile probe: RangeView.subscript(_:) by range of indexes.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_compile_RangeView_subscript_range(_ r: Recorder) {
    let f: (IndexSet.RangeView, Range<IndexSet.RangeView.Index>) -> Slice<IndexSet.RangeView> = { $0[$1] }
    _ = f
    r.record("compiles", true)
}
