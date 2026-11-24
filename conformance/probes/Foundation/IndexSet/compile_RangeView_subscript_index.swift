// SPDX-License-Identifier: Apache-2.0
// Compile probe: RangeView.subscript(_:) by index.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_compile_RangeView_subscript_index(_ r: Recorder) {
    let f: (IndexSet.RangeView, IndexSet.RangeView.Index) -> Range<IndexSet.Element> = { $0[$1] }
    _ = f
    r.record("compiles", true)
}
