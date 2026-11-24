// SPDX-License-Identifier: Apache-2.0
// Compile probe: count(in:) taking Range.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_compile_count_in_range(_ r: Recorder) {
    let f: (IndexSet, Range<IndexSet.Element>) -> Int = { $0.count(in: $1) }
    _ = f
    r.record("compiles", true)
}
