// SPDX-License-Identifier: Apache-2.0
// Compile probe: rangeView(of:) taking Range.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_compile_rangeView_of_range(_ r: Recorder) {
    let f: (IndexSet, Range<IndexSet.Element>) -> IndexSet.RangeView = { $0.rangeView(of: $1) }
    _ = f
    r.record("compiles", true)
}
