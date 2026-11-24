// SPDX-License-Identifier: Apache-2.0
// Compile probe: RangeView.makeIterator().
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_compile_RangeView_makeIterator(_ r: Recorder) {
    let f: (IndexSet.RangeView) -> IndexingIterator<IndexSet.RangeView> = { $0.makeIterator() }
    _ = f
    r.record("compiles", true)
}
