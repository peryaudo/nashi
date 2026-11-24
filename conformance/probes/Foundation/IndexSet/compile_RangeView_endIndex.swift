// SPDX-License-Identifier: Apache-2.0
// Compile probe: RangeView.endIndex.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_compile_RangeView_endIndex(_ r: Recorder) {
    let f: (IndexSet.RangeView) -> IndexSet.RangeView.Index = { $0.endIndex }
    _ = f
    r.record("compiles", true)
}
