// SPDX-License-Identifier: Apache-2.0
// Compile probe: RangeView.index(after:).
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_compile_RangeView_index_after(_ r: Recorder) {
    let f: (IndexSet.RangeView, IndexSet.RangeView.Index) -> IndexSet.RangeView.Index = { $0.index(after: $1) }
    _ = f
    r.record("compiles", true)
}
