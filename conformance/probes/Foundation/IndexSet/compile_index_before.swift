// SPDX-License-Identifier: Apache-2.0
// Compile probe: index(before:).
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_compile_index_before(_ r: Recorder) {
    let f: (IndexSet, IndexSet.Index) -> IndexSet.Index = { $0.index(before: $1) }
    _ = f
    r.record("compiles", true)
}
