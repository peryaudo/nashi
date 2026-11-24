// SPDX-License-Identifier: Apache-2.0
// Compile probe: contains(integersIn:) taking IndexSet.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_compile_contains_integersIn_indexSet(_ r: Recorder) {
    let f: (IndexSet, IndexSet) -> Bool = { $0.contains(integersIn: $1) }
    _ = f
    r.record("compiles", true)
}
