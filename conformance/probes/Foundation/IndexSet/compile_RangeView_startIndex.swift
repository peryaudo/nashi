// SPDX-License-Identifier: Apache-2.0
// Compile probe: RangeView.startIndex.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_compile_RangeView_startIndex(_ r: Recorder) {
    let f: (IndexSet.RangeView) -> IndexSet.RangeView.Index = { $0.startIndex }
    _ = f
    r.record("compiles", true)
}
