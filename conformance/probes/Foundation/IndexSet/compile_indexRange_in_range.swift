// SPDX-License-Identifier: Apache-2.0
// Compile probe: indexRange(in:) taking Range.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_compile_indexRange_in_range(_ r: Recorder) {
    let f: (IndexSet, Range<IndexSet.Element>) -> Range<IndexSet.Index> = { $0.indexRange(in: $1) }
    _ = f
    r.record("compiles", true)
}
